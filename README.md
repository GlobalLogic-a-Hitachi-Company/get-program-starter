# Get Program Starter

Starts a new project from the private `program-starter` repository. For Hitachi Digital teams: your GitHub account must have been invited to that repository.

**Mac** (and Linux, or inside WSL): paste in Terminal

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/GlobalLogic-a-Hitachi-Company/get-program-starter/main/get.sh)"
```

**Windows:** paste in PowerShell, not as administrator

```powershell
irm https://raw.githubusercontent.com/GlobalLogic-a-Hitachi-Company/get-program-starter/main/get.ps1 | iex
```

The scripts install Homebrew and the GitHub tool if they are missing, sign you in to GitHub in the browser, copy the starter into a new folder and run its installer. On Windows, WSL with Ubuntu is installed first when it is missing: this needs administrator approval and one restart, after which you paste the same command again.

## Join a project that exists

Use the command in that project's README. It is the one above with the project's address:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/GlobalLogic-a-Hitachi-Company/get-program-starter/main/get.sh)" get --join <owner>/<repository>
```

```powershell
$env:JOIN_PROJECT='<owner>/<repository>'; irm https://raw.githubusercontent.com/GlobalLogic-a-Hitachi-Company/get-program-starter/main/get.ps1 | iex
```
