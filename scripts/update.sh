#!/bin/bash -x
rdir="$(pwd)"

echo "<html>
        <head>
                <title>Plugwise beta's (USB/Networked) vs Core progress</title>
        </head>
        <body>
                <p><small>Generated $(date -u '+%Y-%m-%d %H:%M UTC')</small></p>
                        <li><a href='beta/index.html'>Plugwise Smile beta</a>
                        <li><a href='usb-beta/index.html'>Plugwise USB beta</a>

	</body>
</html>" >> "${rdir}/index.html"

# Commit only the generated reports, on top of the *current* branch tip.
# The run may have started from an older commit (re-runs, or main moved
# while we were diffing); stage our outputs against the latest tip so the
# push is always a fast-forward and never reverts newer script changes.
git fetch --depth=1 origin "${GITHUB_REF_NAME}"
git reset --mixed FETCH_HEAD
git add -A -- index.html 'beta/*.html' 'usb-beta/*.html'
if git diff --cached --quiet; then
  echo "No changes to publish"
  exit 0
fi
git commit -m "Update: ${GITHUB_REF_NAME} - Diff report completed"
git push origin "HEAD:${GITHUB_REF_NAME}"
