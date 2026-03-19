"""Cook Collect — FastAPI backend."""

import asyncio
from concurrent.futures import ThreadPoolExecutor

from dotenv import load_dotenv
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel

from recipe_extractor import extract_recipe

load_dotenv()

app = FastAPI(title="Cook Collect")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

_executor = ThreadPoolExecutor(max_workers=4)


class ExtractRequest(BaseModel):
    url: str


@app.post("/api/extract")
async def api_extract(req: ExtractRequest):
    loop = asyncio.get_event_loop()
    result = await loop.run_in_executor(_executor, extract_recipe, req.url)
    return JSONResponse(content=result)


if __name__ == "__main__":
    import uvicorn

    uvicorn.run(app, host="0.0.0.0", port=8000, reload=True)
