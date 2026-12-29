import os
import duckdb
import pandas as pd
import streamlit as st

st.set_page_config(
    page_title="LA-to-Chicago Route Weather",
    layout="wide",
)

# Light background theme + hide Deploy button, toolbar, and heading copy-link icons
st.markdown(
    """
    <style>
        /* Force light background & crisp dark text */
        .stApp,
        [data-testid="stAppViewContainer"],
        [data-testid="stMain"],
        [data-testid="stHeader"] {
            background-color: #F8FAFC;
            color: #0F172A;
        }
        h1, h2, h3, h4, p, label, .stMarkdown {
            color: #0F172A !important;
        }
        /* Hide Deploy button & top toolbar */
        .stAppDeployButton { display: none; }
        [data-testid="stToolbar"] { visibility: hidden; }
        header[data-testid="stHeader"] { height: 0rem; }
        /* Hide heading anchor / copy-link icons */
        [data-testid="stHeaderActionElements"],
        a.anchor-link,
        h1 a, h2 a, h3 a, h4 a {
            display: none !important;
        }
    </style>
    """,
    unsafe_allow_html=True,
)

# Known LA -> Chicago freight route coordinates (matched by nearest lat/lon)
ROUTE_CITIES = [
    ("Los Angeles, CA", 34.05, -118.24),
    ("Las Vegas, NV", 36.17, -115.14),
    ("Flagstaff, AZ", 35.20, -111.65),
    ("Albuquerque, NM", 35.08, -106.65),
    ("Amarillo, TX", 35.22, -101.83),
    ("Oklahoma City, OK", 35.47, -97.52),
    ("Denver, CO", 39.74, -104.99),
    ("Omaha, NE", 41.26, -95.93),
    ("Des Moines, IA", 41.59, -93.62),
    ("Davenport, IA", 41.52, -90.58),
    ("St. Louis, MO", 38.63, -90.20),
    ("Bloomington, IL", 40.48, -88.99),
    ("Chicago, IL", 41.88, -87.63),
]


def resolve_city_name(lat: float, lon: float) -> str:
    """Finds the closest city name for a given latitude and longitude."""
    if pd.isna(lat) or pd.isna(lon):
        return "Unknown"
    best_city, best_dist = min(
        ((name, (lat - c_lat) ** 2 + (lon - c_lon) ** 2) for name, c_lat, c_lon in ROUTE_CITIES),
        key=lambda item: item[1],
    )
    return best_city if best_dist <= 1.0 else f"({lat:.2f}, {lon:.2f})"


@st.cache_resource
def get_duckdb_connection() -> duckdb.DuckDBPyConnection:
    con = duckdb.connect(database=":memory:")
    con.execute("INSTALL httpfs; LOAD httpfs;")

    s3_endpoint = os.getenv("S3_ENDPOINT", "silo-warehouse:9000")
    s3_endpoint = s3_endpoint.replace("http://", "").replace("https://", "")
    access_key = os.getenv("AWS_ACCESS_KEY_ID", os.getenv("MINIO_ROOT_USER", "minioadmin"))
    secret_key = os.getenv("AWS_SECRET_ACCESS_KEY", os.getenv("MINIO_ROOT_PASSWORD", "minioadmin"))

    con.execute(f"""
        CREATE OR REPLACE SECRET minio_secret (
            TYPE S3,
            KEY_ID '{access_key}',
            SECRET '{secret_key}',
            ENDPOINT '{s3_endpoint}',
            URL_STYLE 'path',
            USE_SSL false
        );
    """)
    return con


@st.cache_data(ttl=300)
def load_daily_weather() -> pd.DataFrame:
    con = get_duckdb_connection()
    return con.sql("""
        SELECT *
        FROM read_parquet('s3://warehouse/gold/weather_data/daily_location_weather.parquet')
        ORDER BY observation_date_utc DESC, time_utc ASC
    """).df()


def highlight_hazard_row(row: pd.Series) -> list[str]:
    """Colors the row soft red for Severe, soft orange for Caution, and soft green for Normal."""
    severity = str(row.get("driving_hazard_severity", "")).strip().lower()
    if severity == "severe":
        bg = "background-color: #FEE2E2; color: #7F1D1D;"  # Soft Red
    elif severity == "caution":
        bg = "background-color: #FFEDD5; color: #7C2D12;"  # Soft Orange
    else:
        bg = "background-color: #DCFCE7; color: #14532D;"  # Soft Green
    return [bg] * len(row)


def format_bold_time(ts: pd.Timestamp) -> str:
    """Formats timestamp as bold '**HH:MM**'."""
    return f"**{ts:%H:%M}**"


def build_rerouting_table(day_df: pd.DataFrame) -> pd.DataFrame:
    """Groups consecutive Severe hours per city into a structured re-routing table."""
    severe_df = day_df[
        day_df["driving_hazard_severity"].astype(str).str.strip().str.lower() == "severe"
    ].copy()

    if severe_df.empty:
        return pd.DataFrame(columns=["City", "Begin Severe Weather", "End Severe Weather", "Alert"])

    severe_df["ts"] = pd.to_datetime(severe_df["time_utc"])
    rows = []

    for city, group in severe_df.sort_values("ts").groupby("city", sort=True):
        window_id = (group["ts"].diff() > pd.Timedelta(hours=1)).cumsum()
        for _, window in group.groupby(window_id):
            begin_ts = window["ts"].min()
            end_ts = window["ts"].max() + pd.Timedelta(hours=1)
            begin_str = format_bold_time(begin_ts)
            end_str = format_bold_time(end_ts)
            rows.append(
                {
                    "City": city,
                    "Begin Severe Weather": begin_str,
                    "End Severe Weather": end_str,
                    "Alert": f"Re-routing required for {city} from {begin_str} until {end_str}",
                }
            )

    return pd.DataFrame(rows)


# -----------------------------------------------------------------------------
# Load & Filter Data
# -----------------------------------------------------------------------------
df = load_daily_weather()

if df.empty:
    st.title("Current Day Route Weather & Hazard Conditions")
    st.warning("No weather data found in daily_location_weather.parquet.")
    st.stop()

# Map latitude & longitude to readable city names
df["city"] = [resolve_city_name(lat, lon) for lat, lon in zip(df["latitude"], df["longitude"])]

# Filter to the current day (or latest available UTC observation date in the file)
df["observation_date_utc"] = pd.to_datetime(df["observation_date_utc"]).dt.date
today_utc = pd.Timestamp.now("UTC").date()
target_date = today_utc if today_utc in df["observation_date_utc"].values else df["observation_date_utc"].max()

full_day_df = df[df["observation_date_utc"] == target_date].copy()

# -----------------------------------------------------------------------------
# App Layout
# -----------------------------------------------------------------------------
st.title(f"Current Day Route Weather & Hazard Conditions ({target_date} (UTC))")

# -----------------------------------------------------------------------------
# Top Section: Severe Weather Re-Routing Alerts
# -----------------------------------------------------------------------------
st.subheader("Severe Weather Re-Routing Alerts")

reroute_df = build_rerouting_table(full_day_df)
if reroute_df.empty:
    st.success("No severe weather re-routing required.")
else:
    styled_reroute = reroute_df.style.apply(
        lambda r: ["background-color: #FEE2E2; color: #7F1D1D;"] * len(r), axis=1
    ).hide(axis="index")
    st.table(styled_reroute)

st.divider()

# -----------------------------------------------------------------------------
# Bottom Section: Current Day Conditions Table
# -----------------------------------------------------------------------------
st.subheader("Hourly Conditions")

full_day_df["hour_str"] = pd.to_datetime(full_day_df["time_utc"]).dt.strftime("%H:%M")

hours = ["All Hours"] + sorted(full_day_df["hour_str"].unique().tolist())
selected_hour = st.selectbox("Filter Table by Hour", hours, index=0)
table_df = (
    full_day_df
    if selected_hour == "All Hours"
    else full_day_df[full_day_df["hour_str"] == selected_hour]
)

display_cols = [
    "city",
    "hour_str",
    "driving_hazard_severity",
    "hazard_risk_score",
    "weather_description",
    "temperature_2m_c",
    "dew_point_2m_c",
    "dew_point_spread_c",
    "precipitation_mm",
    "snowfall_cm",
    "snow_depth_m",
    "visibility_m",
    "relative_humidity_2m_pct",
    "wind_speed_10m_kmh",
    "wind_gusts_10m_kmh",
    "wind_direction_10m_deg",
]

styled_df = (
    table_df[display_cols]
    .rename(columns={"hour_str": "time"})
    .sort_values(["hazard_risk_score", "city", "time"], ascending=[False, True, True])
    .style.apply(highlight_hazard_row, axis=1)
    .format(precision=2, na_rep="-")
)

st.dataframe(styled_df, use_container_width=True, hide_index=True)
