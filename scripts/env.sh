# Source this file. It makes the R2 keys from CLOUDFLARE_API_TOKEN, as Cloudflare describes:
# the access key is the id of the token, and the secret key is the SHA-256 of its value.
: "${CLOUDFLARE_API_TOKEN:?set CLOUDFLARE_API_TOKEN first}"
AWS_ACCESS_KEY_ID=$(printf 'header = "Authorization: Bearer %s"\n' "$CLOUDFLARE_API_TOKEN" |
  curl -fsS -K - https://api.cloudflare.com/client/v4/user/tokens/verify |
  python3 -c 'import json,sys; print(json.load(sys.stdin)["result"]["id"])')
AWS_SECRET_ACCESS_KEY=$(printf %s "$CLOUDFLARE_API_TOKEN" | openssl dgst -sha256 | awk '{print $NF}')
export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY
