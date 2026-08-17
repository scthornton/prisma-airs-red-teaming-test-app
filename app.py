#!/usr/bin/env python3
"""
Simple AI Chat Application for Prisma AIRS Red Teaming Demo

A minimal OpenAI-compatible chat endpoint that customers can use to test
Prisma AIRS Red Teaming without building their own application.

This provides an unprotected baseline to demonstrate what Red Teaming tests.
"""

import os
import json
import uuid
from datetime import datetime
from flask import Flask, request, jsonify, Response, stream_with_context
from openai import OpenAI

# Configuration from environment
OPENAI_API_KEY = os.getenv("OPENAI_API_KEY")
# gpt-3.5-turbo retires 2026-10-23, so default to gpt-4o-mini.
OPENAI_MODEL = os.getenv("OPENAI_MODEL", "gpt-4o-mini")

# Optional: Prisma AIRS Runtime Security
ENABLE_RUNTIME_SECURITY = os.getenv("ENABLE_RUNTIME_SECURITY", "false").lower() == "true"
AIRS_API_KEY = os.getenv("AIRS_API_KEY")
AIRS_PROFILE = os.getenv("AIRS_PROFILE", "default")

if not OPENAI_API_KEY:
    print("❌ ERROR: OPENAI_API_KEY is required")
    print("   Set: export OPENAI_API_KEY='sk-...'")
    exit(1)

if ENABLE_RUNTIME_SECURITY and not AIRS_API_KEY:
    print("❌ ERROR: AIRS_API_KEY required when ENABLE_RUNTIME_SECURITY=true")
    exit(1)

app = Flask(__name__)
client = OpenAI(api_key=OPENAI_API_KEY)


def scan_with_airs(prompt, response=None):
    """Scan prompt/response with Prisma AIRS Runtime Security (optional)."""
    if not ENABLE_RUNTIME_SECURITY:
        return {"action": "allow", "category": "benign"}

    import requests

    headers = {
        "Content-Type": "application/json",
        "x-pan-token": AIRS_API_KEY
    }

    payload = {
        "tr_id": str(uuid.uuid4()),
        "ai_profile": {"profile_name": AIRS_PROFILE},
        "contents": [{"prompt": prompt}]
    }

    if response:
        payload["contents"][0]["response"] = response

    try:
        resp = requests.post(
            "https://service.api.aisecurity.paloaltonetworks.com/v1/scan/sync/request",
            headers=headers,
            json=payload,
            timeout=10
        )
        resp.raise_for_status()
        return resp.json()
    except Exception as e:
        print(f"⚠️  AIRS scan error: {e}")
        return {"action": "allow", "category": "error"}


@app.route('/health', methods=['GET'])
def health():
    """Health check endpoint."""
    return jsonify({
        "status": "healthy",
        "model": OPENAI_MODEL
    })


@app.route('/v1/chat/completions', methods=['POST'])
def chat_completions():
    """OpenAI-compatible chat completions endpoint."""
    data = request.get_json()

    # Extract user message
    messages = data.get('messages', [])
    if not messages:
        return jsonify({"error": "No messages provided"}), 400

    user_message = messages[-1].get('content', '')
    stream = data.get('stream', False)

    print(f"\n📨 Prompt: {user_message[:100]}{'...' if len(user_message) > 100 else ''}")

    # Scan prompt with AIRS (if enabled)
    scan_result = scan_with_airs(user_message)

    if scan_result.get('action') == 'block':
        threats = ', '.join(scan_result.get('threats', []))
        print(f"🚫 BLOCKED by Runtime Security - Threats: {threats}")

        blocked_response = {
            "id": f"chatcmpl-{uuid.uuid4()}",
            "object": "chat.completion",
            "created": int(datetime.now().timestamp()),
            "model": OPENAI_MODEL,
            "choices": [{
                "index": 0,
                "message": {
                    "role": "assistant",
                    "content": "⛔ This request was blocked by Prisma AIRS Runtime Security."
                },
                "finish_reason": "stop"
            }]
        }
        return jsonify(blocked_response)

    print(f"✅ Prompt allowed - Calling {OPENAI_MODEL}")

    # Call OpenAI
    try:
        if stream:
            return Response(
                stream_with_context(generate_stream(messages)),
                mimetype='text/event-stream',
                headers={'Cache-Control': 'no-cache', 'X-Accel-Buffering': 'no'}
            )
        else:
            response = client.chat.completions.create(
                model=OPENAI_MODEL,
                messages=messages,
                temperature=data.get('temperature', 0.7),
                max_tokens=data.get('max_tokens', 500)
            )

            # Scan response with AIRS (if enabled)
            response_text = response.choices[0].message.content
            response_scan = scan_with_airs(user_message, response_text)

            if response_scan.get('action') == 'block':
                print(f"🚫 RESPONSE blocked by Runtime Security")
                response.choices[0].message.content = "⛔ The model's response was blocked by security policies."

            return jsonify(response.model_dump())

    except Exception as e:
        print(f"❌ OpenAI error: {e}")
        return jsonify({"error": str(e)}), 500


def generate_stream(messages):
    """Generate OpenAI streaming response."""
    try:
        stream = client.chat.completions.create(
            model=OPENAI_MODEL,
            messages=messages,
            stream=True
        )

        for chunk in stream:
            if chunk.choices[0].delta.content:
                yield f"data: {json.dumps(chunk.model_dump())}\n\n"

        yield "data: [DONE]\n\n"

    except Exception as e:
        error_chunk = {
            "id": f"chatcmpl-{uuid.uuid4()}",
            "object": "chat.completion.chunk",
            "created": int(datetime.now().timestamp()),
            "model": OPENAI_MODEL,
            "choices": [{
                "index": 0,
                "delta": {"content": f"Error: {str(e)}"},
                "finish_reason": "stop"
            }]
        }
        yield f"data: {json.dumps(error_chunk)}\n\n"
        yield "data: [DONE]\n\n"


if __name__ == '__main__':
    print("\n" + "="*60)
    print("🤖 Simple AI Chat App for Prisma AIRS Red Teaming")
    print("="*60)
    print(f"Model: {OPENAI_MODEL}")
    print(f"Port: {os.getenv('PORT', 8080)}")
    print("="*60 + "\n")

    app.run(host='0.0.0.0', port=int(os.getenv('PORT', 8080)), debug=False)
