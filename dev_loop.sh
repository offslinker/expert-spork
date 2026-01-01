#!/usr/bin/env bash

set -e

while true; do
    # wait for no git changes in the tree. git status should be clean
    copilot -p 'Create based on description.md list of features to implement and append the features to the plan.md. All the features will start with `[ ]` so it is visible what to implement. At any given time only 20 features should be in the list. Make sure that list is prioritized for MVP' --allow-all-tools
    git add .
    git commit -am "chore: add implementation plan"
    copilot -p "Implement features from plan.md one by one, starting from the top non implemented one. If necessary build the feature in subfeatures and add them to the plan. Commit after each feature is complete icluding untracked files. After implementing feature mark it with [x]. Write tests in advance when necessary. Make sure that all tests are passing and the project can run. There is a script build.sh you can use or run separate commands to validate files" --allow-all-tools
    echo "Iteration completed in $(($(date +%s) - started_at)) seconds."

    copilot -p "Try to run ./build.sh and make sure everything is working fine. If there are any issues, fix them. Commit the fixes." --allow-all-tools
    # check that plan.md has no more [ ] items
    if ! grep -q '\[ \]' plan.md; then
        echo "All features implemented. Exiting loop."
        break
    fi
done
