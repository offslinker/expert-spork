#/usr/bin/env bash

set -e
let started_at=$(date +%s)

    copilot -p 'Create based on description.md list of features to implement and append the features to the plan.md. All the features will start with `[ ]` so it is visible what to implement. At any given time only 20 features should be in the list' --allow-all-tools
    git add .
    git commit -am "chore: add implementation plan"
    copilot -p "Implement features from plan.md one by one, committing after each feature is complete. After implementing feature mark it with [x]. Write tests in advance when necessary" --allow-all-tools
    # sleep 4
