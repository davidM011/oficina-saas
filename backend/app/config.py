from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_name: str = "projeto_mecanico_api"
    environment: str = "dev"
    database_url: str = "postgresql+psycopg://postgres:postgres@localhost:5433/projeto_mecanico"

    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8")


settings = Settings()

