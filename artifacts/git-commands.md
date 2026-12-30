# Set version (update this value as needed)
export VERSION="v0r1m5"

# Write a clean version file
cat > release.txt << EOF
A growing collection of open-source agent harnesses
=============================
Version: ${VERSION:-unknown}
Pushed to GitHub: $(date '+%Y-%m-%d %H:%M:%S %Z')
EOF

# Initialize and connect to remote (only needed once)
git init
git remote add origin https://github.com/oattia-ot/agent-harnesses.git
git branch -M main

# Stage, commit and push
git add .
git commit -m "${VERSION}"
git push -u origin main          # preferred: sets upstream tracking
# git push -f origin main        # only when you intentionally want to overwrite remote history