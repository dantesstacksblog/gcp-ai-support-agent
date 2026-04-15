# GCP AI Customer Support Agent

A proof-of-concept customer support assistant built on Google Cloud using Vertex AI, BigQuery, Cloud Run, and Terraform.

## Why I built this
This project demonstrates how agentic AI can be combined with enterprise data systems to support customer service workflows such as order tracking and account support.

## Architecture
User -> FastAPI API -> Agent Logic -> BigQuery -> Vertex AI (Gemini) -> Response

## Tech Stack
- Python / FastAPI
- Google Cloud Run
- Vertex AI (Gemini)
- BigQuery
- Terraform
- GitHub Actions

## Features
- Natural language support queries
- Structured order lookup in BigQuery
- LLM-generated grounded responses
- Cloud-native deployment
- Infrastructure as code

## Sample prompt
"Where is order 12345?"

## Future improvements
- Add function calling / tool calling
- Add conversation memory
- Add call transcript summarization
- Add agent handoff to human support