#!/bin/bash
if [ "${1}" == "" ]; then
        echo "Syntax: ${0} {beta|usb-beta}"
fi
clonedir="$(pwd)/clones/${1}"
coredir="${clonedir}/ha-core/homeassistant/components/plugwise/"
prdir="${clonedir}/pw-core/homeassistant/components/plugwise/"
betadir="${clonedir}/${1}/custom_components/plugwise/"
bmdir="$(pwd)/clones/${1}-main/custom_components/plugwise/"
difffile="${clonedir}/plugwise.diff"
pdir="$(pwd)/${1}"

branches="${pdir}/branches.txt"

generated="$(date -u '+%Y-%m-%d %H:%M UTC')"
coresha="$(git -C "${coredir}" rev-parse --short HEAD)"
betasha="$(git -C "${bmdir}" rev-parse --short HEAD)"
runlink=""
if [ -n "${GITHUB_RUN_ID}" ]; then
        runlink=" - <a href='${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/actions/runs/${GITHUB_RUN_ID}'>run</a>"
fi

git config --global user.name 'diff2html'
git config --global user.email 'plugwise@users.noreply.github.com'

cd "${clonedir}" || exit
echo "" >  "${difffile}"
diff --ignore-matching-lines="pw-beta" -X "${pdir}/ignorelist.txt" -ur "${coredir}/" "${betadir}/" >> "${difffile}"

diff2html -s "side" -F "${pdir}/diff.html" -i file -- "${difffile}" || exit 1

echo "<html>
        <head>
                <title>Plugwise ${1} Core/${1} progress</title>
        </head>
        <body>

                <p><small>Generated ${generated} (HA core dev @ ${coresha}, ${1} main @ ${betasha})${runlink}</small></p>

                <p>Active ${1}-branch vs active HA-core differences</p>
                <ul>
                        <li><a href='diff.html'>Unified diff core:dev vs ${1}:main</a></li>" > "${pdir}/index.html"

echo "
                </ul>
                <p>Branch differences (still in ${1})</p>
                <ul>" >> "${pdir}/index.html"

cd "${betadir}" && git branch -r | grep -v -- '->' | while read -r betabranch
do
	# Strip origin/
	betabranchname=${betabranch//origin\//}

        cd "${betadir}" || exit
        git checkout "${betabranch}"

        cd "$clonedir" || exit
        echo "" >  "${difffile}"
        diff -X "${pdir}/ignorelist.txt" -ur "${betadir}/" "${coredir}/" >> "${difffile}"

        diff2html -s "side" -F "${pdir}/diff_${betabranchname}.html" -i file -- "${difffile}"

        echo "
                        <li><a href='diff_${betabranchname}.html'>Unified diff core:dev vs ${1}:${betabranch}</a></li>" >> "${pdir}/index.html"

        cd "${betadir}" || exit
        git checkout main
done

echo "
                </ul>
                <p>Various PR branch differences against Core (dev/upstreaming)</p>
                <ul>" >> "${pdir}/index.html"

while read -r prbranch
do
        cd "${prdir}" || exit
        git checkout "${prbranch}"
        git fetch origin "${prbranch}"
        git rebase "origin/${prbranch}"

        cd "$clonedir" || exit
        echo "" >  "${difffile}"
        diff -X "${pdir}/ignorelist.txt" -ur "${coredir}/" "${prdir}/" >> "${difffile}"

        diff2html -s "side" -F "${pdir}/diff_${prbranch}.html" -i file -- "${difffile}"

        justprbranch=${prbranch//^plugwise-/}
        echo "
                        <li><a href='diff_${prbranch}.html'>Unified diff core:dev vs pw-core:${prbranch}</a> - <a href='https://github.com/plugwise/progress/blob/main/${justprbranch}.md'>PR suggested text</a> (<a href='https://raw.githu
busercontent.com/plugwise/progress/main/${justprbranch}.md'>raw</a>) - <a href='https://github.com/home-assistant/core/compare/dev...plugwise:${prbranch}?expand=1'>Create PR@Core</a></li>" >> "${pdir}/index.html"

        cd "${betadir}" || exit
        git checkout main
done < "${branches}"


cd "${clonedir}" || exit

echo "
                        <p>(Don't forget to click the 'PR suggested text' first (in raw) so you can copy it to the 'Create PR@core' link :)<p>
                </ul>" >> "${pdir}/index.html"

echo "
                </ul>
                <p>Various PR branch differences against -${1} main (downstreaming/verify)</p>
                <ul>" >> "${pdir}/index.html"

while read -r prbranch
do
        cd "${prdir}" || exit
        git checkout "${prbranch}"

        cd "${clonedir}" || exit
        echo "" >  "${difffile}"
        diff -X "${pdir}/ignorelist.txt" -ur "${bmdir}/" "${prdir}/" >> "${difffile}"

        diff2html -s "side" -F "${pdir}/bm_diff_${prbranch}.html" -i file -- "${difffile}"

        justprbranch=${prbranch//^plugwise-/}
        echo "
                        <li><a href='bm_diff_${prbranch}.html'>Unified diff ${1}:main vs pw-core:${prbranch}</a></li>" >> "${pdir}/index.html"

        cd "${betadir}" || exit
        git checkout main
done < "${branches}"


cd "${clonedir}" || exit

echo "
                </ul>
        </body>
</html>" >> "${pdir}/index.html"

