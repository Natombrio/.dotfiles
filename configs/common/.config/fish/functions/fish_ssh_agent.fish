function __ssh_agent_is_started -d "check if ssh agent is already started"
   if begin; test -f $SSH_ENV; and test -z "$SSH_AGENT_PID"; end
      source $SSH_ENV > /dev/null
   end

   if test -z "$SSH_AGENT_PID"
      return 1
   end

   ps -ef | grep $SSH_AGENT_PID | grep -v grep | grep -q ssh-agent
   #pgrep ssh-agent
   return $status
end


function __ssh_agent_start
    if set -q HYPRLAND_INSTANCE_SIGNATURE; and set -q XDG_RUNTIME_DIR
        # Fixed socket for Hyprland
        ssh-agent -a "$XDG_RUNTIME_DIR/ssh-agent.socket" -c | sed 's/^echo/#echo/' > $SSH_ENV
    else
        # Original behavior for WSL and other environments
        ssh-agent -c | sed 's/^echo/#echo/' > $SSH_ENV
    end

    chmod 600 $SSH_ENV
    source $SSH_ENV > /dev/null
end


function fish_ssh_agent --description "Start ssh-agent if not started yet, or uses already started ssh-agent."
   if test -z "$SSH_ENV"
      set -xg SSH_ENV $HOME/.ssh/environment
   end

   if not __ssh_agent_is_started
      __ssh_agent_start
   end
end
