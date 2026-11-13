from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_env: str = "development"
    api_host: str = "0.0.0.0"
    api_port: int = 8000
    supabase_url: str = "https://YOUR_PROJECT.supabase.co"
    supabase_anon_key: str = "YOUR_ANON_KEY"
    supabase_service_role_key: str = "YOUR_SERVICE_ROLE_KEY"
    supabase_jwt_secret: str = "YOUR_JWT_SECRET"
    allow_anonymous: bool = True
    model_dir: str = "data/models"
    plantnet_api_key: str = ""
    plant_id_api_key: str = ""
    perenual_api_key: str = ""
    trefle_api_key: str = ""
    open_meteo_api_key: str = ""
    ingest_user_agent: str = "PlantPotCareBot/1.0 (+https://github.com/plantpot)"
    ingest_secret: str = ""

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")


settings = Settings()
