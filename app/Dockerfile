FROM python:3.11-slim
WORKDIR /app
COPY requriments.txt .
RUN pip install --no-cache-dir -r requriments.txt
COPY . . 
EXPOSE 80
CMD [ "python", "app.py" ]