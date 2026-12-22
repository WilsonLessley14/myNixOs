{ self, ... }: {
  flake.nixosModules.documents = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      # cli tool for pdf management
      poppler-utils

      # for compiling typst files (.md alternative)
      typst

      #pdf viewer, auto-reload + annotations
      kdePackages.okular
      
      # compile a .typ into a /tmp pdf-preview and open it with okular (auto-reloads)
      (writeShellScriptBin "typst-preview" ''
        typst_file="$1"
        if [ -z "$typst_file" ]; then
          echo "usage: typst-preview <file.typ>"
          exit 1
        fi

        # /tmp/<basename>.pdf  (basename avoids nested /tmp/home/... paths)
        name="$(basename "$typst_file")"; name="''${name%.*}"
        pdf_preview="/tmp/$name.pdf"
        pidfile="/tmp/typst-preview.$name.pids"

        # tear down any previous preview for this file so we don't orphan a watcher
        if [ -f "$pidfile" ]; then
          while read -r pid; do kill "$pid" 2>/dev/null; done < "$pidfile"
          rm -f "$pidfile"
        fi

        logfile="/tmp/typst-preview.$name.log"

        # compile once so the file exists before okular opens it
        typst compile "$typst_file" "$pdf_preview"

        # redirect output so the background jobs don't consume the terminal;
        # watch's compile log goes to a file, okular's Qt noise to /dev/null
        typst watch "$typst_file" "$pdf_preview" >"$logfile" 2>&1 &
        echo $! > "$pidfile"
        okular "$pdf_preview" >/dev/null 2>&1 &
        echo $! >> "$pidfile"

        echo "watching  $typst_file"
        echo "preview   $pdf_preview (okular)"
        echo "log       $logfile   (tail -f to see compile errors)"
        echo "edit live nvim $typst_file"
        echo "stop      typst-preview-down $typst_file"
      '')

      # stop a running preview (watch + okular). no arg = stop all previews.
      (writeShellScriptBin "typst-preview-down" ''
        shopt -s nullglob
        if [ -n "$1" ]; then
          name="$(basename "$1")"; name="''${name%.*}"
          pidfiles=("/tmp/typst-preview.$name.pids")
        else
          pidfiles=(/tmp/typst-preview.*.pids)
        fi

        found=0
        for pf in "''${pidfiles[@]}"; do
          [ -f "$pf" ] || continue
          found=1
          echo "stopping preview: $pf"
          while read -r pid; do
            kill "$pid" 2>/dev/null && echo "  killed $pid"
          done < "$pf"
          rm -f "$pf"
        done
        [ "$found" -eq 0 ] && echo "no running typst previews found"
      '')
    ];

    # Fonts must be registered with fontconfig via fonts.packages, NOT
    # environment.systemPackages — otherwise fc-list (and Typst, which uses the
    # same font DB) can't find them, even though the package builds fine.
    fonts.packages = with pkgs; [
      # ~= calibri
      carlito
    ];
  };
}
