#!/bin/bash
set -euo pipefail
source ~/.profile >/dev/null 2>&1 || true
cd /home/pi/.openclaw/workspace/cotw
# ensure branch main
git branch -M main || true
# get login
curl -s -H "Authorization: token $GH_TOKEN" https://api.github.com/user > /tmp/ghuser.json
LOGIN=$(grep -m1 '"login":' /tmp/ghuser.json | sed -E 's/.*"login":[[:space:]]*"([^\"]+)".*/\1/')
if [ -z "$LOGIN" ]; then echo "ERROR: unable to read GitHub user from GH_TOKEN"; cat /tmp/ghuser.json; exit 2; fi
echo "GitHub user: $LOGIN"
# create repo payload
printf '{"name":"cotw","description":"Fan site for theHunter: Call of the Wild","private":false}' > /tmp/ghpayload.json
HTTP_CODE=$(curl -s -o /tmp/ghrepo.out -w "%{http_code}" -H "Authorization: token $GH_TOKEN" -d @/tmp/ghpayload.json https://api.github.com/user/repos)
if [ "$HTTP_CODE" -ge 200 ] && [ "$HTTP_CODE" -lt 300 ]; then echo "REPO_CREATED"; elif [ "$HTTP_CODE" -eq 422 ]; then echo "REPO_EXISTS_OR_CONFLICT"; else echo "REPO_CREATE_FAILED status=$HTTP_CODE"; cat /tmp/ghrepo.out; exit 3; fi
# add remote and push
git remote remove origin 2>/dev/null || true
git remote add origin https://github.com/$LOGIN/cotw.git
echo "Pushing to https://github.com/$LOGIN/cotw.git ..."
git push --set-upstream https://$GH_TOKEN@github.com/$LOGIN/cotw.git main
echo "PUSH_OK: https://github.com/$LOGIN/cotw"
