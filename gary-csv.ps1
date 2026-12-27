# GARY GITTER
# v3

#region VARIABLES

Write-Host $args

$currentDirectory = Get-Location
$csvFile = Join-Path $currentDirectory "gitlist.csv"

#TODO: Allow user to specify csv file as commandline argument

#endregion

#region FUNCTIONS
function CustomWrite {
  param ([string]$text)
  Write-Host $text -ForegroundColor Yellow
}

function HandleGit {
  param ([string]$studentName, [string]$subdir, [string]$gitlink)

  $BaseDirectory = Get-Location

  $gitlink = $gitlink.Trim();
  $GitTargetDir = Join-Path $BaseDirectory $studentName $subdir

  
  # Check if we should pull or clone based on whether .git folder exists
  if (Test-Path (Join-Path $GitTargetDir ".git") -PathType Container) {
    CustomWrite "  $studentName/$subdir Git directory found, pulling..."
    Set-Location -Path $GitTargetDir
    git pull
    Set-Location -Path $BaseDirectory
  }
  else {
    Write-Output "  $studentName : no Git directory found in subdirectory $subdir, cloning..."

    CheckAndCreateFolder $GitTargetDir

    git clone $gitlink $GitTargetDir
  }
  
}

function CheckAndCreateFolder {
  param ([string]$folderName)

  if (-not (Test-path $folderName -PathType Container)) {
    CustomWrite "  $folderName folder does not exist. Creating it now."
    [void](New-Item -Path "$folderName" -ItemType "directory")
  }
  else {
    CustomWrite "  $folderName folder already exists"
  }
}

function ParseFile {
  param ([string]$csvFile)

  $baseDirectory = Get-Location
  $LastCourse = ""
  $LastAssignment = ""

  Import-Csv $csvFile | ForEach-Object {
    $CourseName = $_.Course ?? ""
    $AssignmentName = $_.Assignment ?? ""
    $StudentName = $_.Name ?? ""
    $GitLinksString = $_.Urls ?? ""


    # See if we should change Course (class) folder
    if ((-not $LastCourse -eq $CourseName) -or (-not $LastAssignment -eq $AssignmentName)) {
      CustomWrite "Working on $CourseName / $AssignmentName"

      $safeCourseName = $CourseName.Split([IO.Path]::GetInvalidFileNameChars()) -join '_'
      $safeAssignmentName = $AssignmentName.Split([IO.Path]::GetInvalidFileNameChars()) -join '_'


      $courseFolder = Join-Path $baseDirectory "$safeAssignmentName $safeCourseName"
      CheckAndCreateFolder $courseFolder
      Set-Location -Path $courseFolder

      $LastCourse = $CourseName
      $LastAssignment = $AssignmentName
    }

    CustomWrite ("=" * 80)
    CustomWrite "  $studentName"
    CustomWrite ("-" * 80)

    $GitLinks = $GitLinksString.Split(",")

    if ($GitLinks.Count -eq 1) {
      CustomWrite "  Single git link candidate found."

      HandleGit $StudentName "." $GitLinks[0]
    }
    elseif ($GitLinks.Count -gt 1) {
      CustomWrite "  Multiple git link candidates found."

      $LinkNum = 1
      for ($i = 0; $i -lt $GitLinks.Count; $i++) {
        $GitLink = $GitLinks[0].Trim('"')
        HandleGit $StudentName "git$LinkNum" $GitLink
        ++$linkNum
      }
    }
    else {
      CustomWrite "  No git link candidates found for $studentName, skipping."
    }
  }

  Set-Location $baseDirectory
}

#endregion

if (!(Test-Path($csvFile))) {
  Write-Output "Can't find gitlist.csv, exiting"
  $host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
  Exit
}

# -- MAIN PROGRAM
ParseFile $csvFile

read-host "`nPress ENTER to continue..."