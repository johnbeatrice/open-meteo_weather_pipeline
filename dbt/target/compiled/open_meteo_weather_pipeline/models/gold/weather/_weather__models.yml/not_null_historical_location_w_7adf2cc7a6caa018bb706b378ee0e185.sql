
    
    



select max_hourly_hazard_risk_score
from "memory"."main"."historical_location_weather_extremes"
where max_hourly_hazard_risk_score is null


