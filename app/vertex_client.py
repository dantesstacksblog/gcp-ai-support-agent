import os
import vertexai
from vertexai.generative_models import GenerativeModel


class VertexAIService:
    def __init__(self) -> None:
        project_id = os.getenv("GCP_PROJECT_ID")
        region = os.getenv("GCP_REGION", "us-central1")
        model_name = os.getenv("VERTEX_MODEL", "gemini-1.5-pro")

        vertexai.init(project=project_id, location=region)
        self.model = GenerativeModel(model_name)

    def generate_response(self, prompt: str) -> str:
        response = self.model.generate_content(prompt)
        return response.text if response.text else "I could not generate a response."