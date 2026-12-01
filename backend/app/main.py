from fastapi import FastAPI

app = FastAPI(title="MyCSD Event System API")

@app.get("/")
def home():
    return {"message": "Welcome to MyCSD Backend!"}

@app.get("/test")
def test():
    return {"status": "success", "message": "FastAPI is working!"}