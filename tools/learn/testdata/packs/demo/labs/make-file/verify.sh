#!/usr/bin/env bash
if [ -f notes.txt ]; then echo "notes.txt exists"; else echo "notes.txt is missing"; exit 1; fi
