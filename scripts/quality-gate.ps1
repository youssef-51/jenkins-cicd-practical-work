# Interroge SonarQube (sans webhook) et echoue si le Quality Gate est refuse.
$ErrorActionPreference = 'Stop'
$rapport = Get-Content 'target/sonar/report-task.txt'
$ceUrl = (($rapport | Where-Object { $_ -like 'ceTaskUrl=*' }) -replace '^ceTaskUrl=', '')
$hote = (($rapport | Where-Object { $_ -like 'serverUrl=*' }) -replace '^serverUrl=', '')
$cle = (($rapport | Where-Object { $_ -like 'projectKey=*' }) -replace '^projectKey=', '')
$entete = @{ Authorization = 'Basic ' + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes($env:SONAR_AUTH_TOKEN + ':')) }
$analyse = $null
for ($i = 0; $i -lt 60; $i++) {
    $tache = (Invoke-RestMethod -Headers $entete -Uri $ceUrl).task
    Write-Output ("Tache Sonar : " + $tache.status)
    if ($tache.status -eq 'SUCCESS') { $analyse = $tache.analysisId; break }
    if ($tache.status -in 'FAILED', 'CANCELED') { throw 'Analyse Sonar en echec' }
    Start-Sleep -Seconds 3
}
if (-not $analyse) { throw 'Delai depasse' }
$statut = (Invoke-RestMethod -Headers $entete -Uri ($hote + '/api/qualitygates/project_status?analysisId=' + $analyse)).projectStatus
Write-Output ("Quality Gate : " + $statut.status)
foreach ($c in $statut.conditions) {
    Write-Output ("  " + $c.metricKey + " = " + $c.actualValue + " (seuil " + $c.errorThreshold + ") -> " + $c.status)
}
if ($statut.status -ne 'OK') { Write-Output 'Quality Gate REFUSE'; exit 1 }
Write-Output 'Quality Gate ACCEPTE'
