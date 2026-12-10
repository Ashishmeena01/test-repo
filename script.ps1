# sync-branches.ps1
# Flow: ashish -> check -> main (via PR)

$ErrorActionPreference = "Stop"

function Run-Git {
    param([string[]]$ArgsList)

    Write-Host "`n> git $($ArgsList -join ' ')" -ForegroundColor Cyan

    & git @ArgsList

    if ($LASTEXITCODE -ne 0) {
        throw "Git command failed. Stopping to protect your branches."
    }
}

try {
    # 1. Verify repository
    git rev-parse --is-inside-work-tree | Out-Null

    if ($LASTEXITCODE -ne 0) {
        throw "Not inside a Git repository."
    }

    # 2. Finish existing rebase, if one is active
    $status = git status --porcelain
    if ($LASTEXITCODE -ne 0) { throw "Cannot read Git status." }

    if ($status) {
        throw "Working tree has uncommitted changes. Commit or stash them first."
    }

    $gitDir = git rev-parse --git-dir
    $rebaseMerge = Join-Path $gitDir "rebase-merge"
    $rebaseApply = Join-Path $gitDir "rebase-apply"

    if ((Test-Path $rebaseMerge) -or (Test-Path $rebaseApply)) {
        Write-Host "Finishing existing rebase..." -ForegroundColor Yellow
        Run-Git @("-c", "core.editor=true", "rebase", "--continue")
    }

    # 3. Fetch latest remote branches
    Run-Git @("fetch", "origin")

    # 4. Update ashish
    Run-Git @("switch", "ashish")
    Run-Git @("merge", "--ff-only", "origin/ashish")

    # 5. Push ashish
    Run-Git @("push", "origin", "ashish")

    # 6. Update check
    Run-Git @("switch", "check")
    Run-Git @("pull", "--ff-only", "origin", "check")

    # 7. Merge ashish into check
    Run-Git @("merge", "--no-ff", "ashish",
        "-m", "Merge ashish into check")

    # 8. Push check
    Run-Git @("push", "origin", "check")

    Write-Host "`nSUCCESS: ashish -> check synchronized!" `
        -ForegroundColor Green

    Write-Host "main remains unchanged. Create a PR from check to main."

    Run-Git @("status")
}
catch {
    Write-Host "`nSTOPPED: $($_.Exception.Message)" `
        -ForegroundColor Red
    Write-Host "Inspect git status before continuing."
    exit 1
}