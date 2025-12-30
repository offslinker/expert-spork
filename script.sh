#!/usr/bin/env bash

set -e

while true; do
    # wait for no git changes in the tree. git status should be clean
    while [[ -n $(git status --porcelain) ]]; do
        echo "Waiting for git tree to be clean..."
        sleep 5
        read -p "Press enter to continue once the git tree is clean"
    done
    copilot -p "Make sure that the project is in a compilable and runnable state. Fix any issues you find. Commit the changes including untracked files" --allow-all-tools
    let started_at=$(date +%s)
    copilot -p 'Create based on description.md list of features to implement and append the features to the plan.md. All the features will start with `[ ]` so it is visible what to implement. At any given time only 20 features should be in the list. Make sure that list is prioritized for MVP' --allow-all-tools
    git add .
    git commit -am "chore: add implementation plan"
    copilot -p "Implement features from plan.md one by one, starting from the top non implemented one. If necessary build the feature in subfeatures and add them to the plan. Commit after each feature is complete icluding untracked files. After implementing feature mark it with [x]. Write tests in advance when necessary. Make sure that all tests are passing and the project can run. There is a script build.sh you can use or run separate commands to validate files" --allow-all-tools
    copilot -p "Create a suggestion for what new features to implement next based on plan.md and description.md. Append the new features to new_features.md. Each feature should start with [ ] so it is visible what to implement. At any given time only 20 features should be in the list" --allow-all-tools
    copilot -p "Modify description.md to reflect ideas for new features" --allow-all-tools
    echo "Iteration completed in $(($(date +%s) - started_at)) seconds."

done
