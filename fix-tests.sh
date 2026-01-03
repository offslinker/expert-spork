#!/usr/bin/env bash

while ! ./build.sh ; do
  copilot --allow-all-tools -p "My build.sh script is failing. Please help me fix the errors so that it builds successfully."
done
