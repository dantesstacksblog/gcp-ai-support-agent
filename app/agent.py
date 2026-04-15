import re
from app.bigquery_client import BigQueryService
from app.vertex_client import VertexAIService
from app.prompt import SYSTEM_PROMPT


class SupportAgent:
    def __init__(self) -> None:
        self.bq = BigQueryService()
        self.vertex = VertexAIService()

    def extract_order_id(self, message: str) -> str | None:
        match = re.search(r"\b(?:order\s*)?(\d{5,})\b", message.lower())
        return match.group(1) if match else None

    def should_query_order_data(self, message: str) -> bool:
        keywords = [
            "order",
            "delivery",
            "shipment",
            "shipping",
            "status",
            "track",
            "where is",
        ]
        lowered = message.lower()
        return any(keyword in lowered for keyword in keywords)

    def handle(self, message: str) -> dict:
        used_bigquery = False
        order_data = None

        if self.should_query_order_data(message):
            order_id = self.extract_order_id(message)
            if order_id:
                order_data = self.bq.get_order_by_id(order_id)
                used_bigquery = True

        prompt = f"""
{SYSTEM_PROMPT}

User message:
{message}

Structured order data:
{order_data}
"""

        answer = self.vertex.generate_response(prompt)

        return {
            "answer": answer,
            "used_bigquery": used_bigquery,
            "order_data": order_data,
        }