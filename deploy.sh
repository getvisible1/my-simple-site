#!/bin/bash

# Cloudflare Pages API Deployment Script
# Usage: ./deploy.sh

# Set your credentials (get these from Cloudflare dashboard)
CF_API_TOKEN="0c1cfbe758048353ad6ddbd8b7515e8e267d4"
CF_ACCOUNT_ID="mikey@ladezign.com"
PROJECT_NAME="my-simple-site"

echo "🚀 Deploying to Cloudflare Pages..."

# Create tar.gz of the project
echo "📦 Creating deployment package..."
tar -czf deployment.tar.gz index.html css/ js/ images/ 2>/dev/null

# Check if project exists, create if not
echo "🔍 Checking if project exists..."
PROJECT_CHECK=$(curl -s -X GET "https://api.cloudflare.com/client/v4/accounts/$CF_ACCOUNT_ID/pages/projects/$PROJECT_NAME" \
  -H "Authorization: Bearer $CF_API_TOKEN")

if echo "$PROJECT_CHECK" | grep -q '"success":false'; then
  echo "📝 Creating new project..."
  curl -s -X POST "https://api.cloudflare.com/client/v4/accounts/$CF_ACCOUNT_ID/pages/projects" \
    -H "Authorization: Bearer $CF_API_TOKEN" \
    -H "Content-Type: application/json" \
    --data "{\"name\":\"$PROJECT_NAME\"}" > /dev/null
fi

# Deploy the site
echo "🌐 Deploying to Cloudflare Pages..."
DEPLOY_RESPONSE=$(curl -s -X POST "https://api.cloudflare.com/client/v4/accounts/$CF_ACCOUNT_ID/pages/projects/$PROJECT_NAME/deployments" \
  -H "Authorization: Bearer $CF_API_TOKEN" \
  -F "file=@deployment.tar.gz")

if echo "$DEPLOY_RESPONSE" | grep -q '"success":true'; then
  echo "✅ Deployment successful!"
  URL=$(echo "$DEPLOY_RESPONSE" | grep -o '"url":"[^"]*' | cut -d'"' -f4)
  echo "🔗 Your site is live at: $URL"
else
  echo "❌ Deployment failed:"
  echo "$DEPLOY_RESPONSE"
fi

# Clean up
rm -f deployment.tar.gz

echo "🎉 Done!"
