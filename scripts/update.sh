#!/bin/bash -x
rdir="$(pwd)"

echo "<html>
        <head>
                <title>Plugwise beta's (USB/Networked) vs Core progress</title>
        </head>
        <body>
                        <li><a href='beta/index.html'>Plugwise Smile beta</a>
                        <li><a href='usb-beta/index.html'>Plugwise USB beta</a>

	</body>
</html>" >> "${rdir}/index.html"

git add -A
if git diff --cached --quiet; then
  echo "No changes to publish"
  exit 0
fi
git commit -m "Update: ${GITHUB_REF_NAME} - Diff report completed"
git push origin "HEAD:${GITHUB_REF_NAME}"
