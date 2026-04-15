from fastapi import FastAPI
from app.schemas import ChatRequest, ChatResponse
from app.agent import SupportAgent

app = FastAPI(title="GCP AI Support Agent")
agent = SupportAgent()


@app.get("/health")
def health() -> dict:
    return {"status": "ok"}


@app.post("/chat", response_model=ChatResponse)
def chat(request: ChatRequest) -> ChatResponse:
    result = agent.handle(request.message)
    return ChatResponse(**result)