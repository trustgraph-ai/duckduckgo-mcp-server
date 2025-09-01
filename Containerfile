
FROM python:3.12-slim

WORKDIR /app

# Install dependencies
RUN pip install --no-cache-dir \
    mcp \
    httpx \
    beautifulsoup4

# Copy the MCP server script
COPY ddg-mcp-server.py /app/

# Expose the MCP server port
EXPOSE 9870

# Run the MCP server
CMD ["python", "ddg-mcp-server.py"]

