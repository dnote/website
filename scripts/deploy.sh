#!/bin/bash
# Deploy the website.
# Env vars:
# * CLOUDFRONT_ID - CloudFront distribution ID
# * BUCKET_NAME - S3 bucket name
set -eux

dir=$(dirname "${BASH_SOURCE[0]}")
basePath="$dir/.."

if [ -z "${CLOUDFRONT_ID:-}" ]; then
  echo "Error: CLOUDFRONT_ID environment variable is not set"
  exit 1
fi

if [ -z "${BUCKET_NAME:-}" ]; then
  echo "Error: BUCKET_NAME environment variable is not set"
  exit 1
fi

# build
# Start from an empty public/ so pages that were removed are not uploaded again.
hugo --minify --cleanDestinationDir

# Add the installation script
echo "Fetching install script..."
curl -fsSL https://raw.githubusercontent.com/dnote/dnote/refs/heads/master/install.sh -o public/install

# upload
# Pages and other unfingerprinted files must be revalidated on every visit.
# Without a Cache-Control header, browsers cache them heuristically and can keep
# showing an old page that points to an old stylesheet.
aws s3 sync public "$BUCKET_NAME" \
  --delete \
  --exclude "js/*" \
  --exclude "sass/*" \
  --cache-control "no-cache" \
  --acl=public-read

aws s3 sync public/js "$BUCKET_NAME/js" \
  --delete \
  --cache-control "max-age=31536000,public" \
  --acl=public-read
aws s3 sync public/sass "$BUCKET_NAME/sass" \
  --delete \
  --cache-control "max-age=31536000,public"  \
  --acl=public-read

# invalidate cdn cache
aws cloudfront create-invalidation --distribution-id "$CLOUDFRONT_ID" --paths "/*"
