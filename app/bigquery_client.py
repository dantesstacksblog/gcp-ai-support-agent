import os
from google.cloud import bigquery


class BigQueryService:
    def __init__(self) -> None:
        self.client = bigquery.Client()
        self.project_id = os.getenv("GCP_PROJECT_ID")
        self.dataset = os.getenv("BQ_DATASET", "support_demo")
        self.table = os.getenv("BQ_TABLE", "orders")

    def get_order_by_id(self, order_id: str) -> dict | None:
        query = f"""
        SELECT order_id, customer_name, order_status, estimated_delivery_date, last_updated
        FROM `{self.project_id}.{self.dataset}.{self.table}`
        WHERE order_id = @order_id
        LIMIT 1
        """

        job_config = bigquery.QueryJobConfig(
            query_parameters=[
                bigquery.ScalarQueryParameter("order_id", "STRING", order_id)
            ]
        )

        rows = list(self.client.query(query, job_config=job_config).result())

        if not rows:
            return None

        row = rows[0]
        return {
            "order_id": row["order_id"],
            "customer_name": row["customer_name"],
            "order_status": row["order_status"],
            "estimated_delivery_date": (
                str(row["estimated_delivery_date"])
                if row["estimated_delivery_date"] is not None
                else None
            ),
            "last_updated": str(row["last_updated"]) if row["last_updated"] else None,
        }