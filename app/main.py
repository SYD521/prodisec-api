from fastapi import FastAPI

app = FastAPI(
    title="Prodisec API",
    version="1.0.0",
)

@app.get("/")
def home():
    return {
        "message": "Prodisec API funcionando correctamente"
    }