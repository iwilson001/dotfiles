#!/bin/bash

SESSION=pc-to-iphone-msg
ROOT=~/repos/pc-to-iphone-msg

tmux has-session -t $SESSION 2>/dev/null && exec tmux attach -t $SESSION

tmux new-session -d -s $SESSION -n root
tmux split-window -t $SESSION:root -h
tmux send-keys -t $SESSION:root.1 "cd $ROOT" C-m
tmux send-keys -t $SESSION:root.2 "cd $ROOT" C-m

tmux new-window -t $SESSION -n vim
tmux send-keys -t $SESSION:vim "cd $ROOT" C-m

tmux new-window -t $SESSION -n ai
tmux send-keys -t $SESSION:ai "cd $ROOT" C-m

tmux new-window -t $SESSION -n terms
tmux send-keys -t $SESSION:terms "cd $ROOT" C-m
