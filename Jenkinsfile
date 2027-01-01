pipeline {
    agent any

    options {
        skipDefaultCheckout()
    }

    environment {
        JAR = 'target\\reservations-1.0.0.jar'
        PORT = '8099'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Vérification Maven') {
            steps {
                bat 'mvn -B clean verify'
            }
            post {
                always {
                    junit 'target/surefire-reports/TEST-*.xml'
                }
            }
        }

        stage('Archivage et empreinte') {
            steps {
                bat 'powershell -NoProfile -Command "(Get-FileHash -Algorithm SHA256 %JAR%).Hash.ToLower() + \'  reservations-1.0.0.jar\' | Set-Content -Encoding ascii target\\reservations-1.0.0.jar.sha256"'
                bat 'type target\\reservations-1.0.0.jar.sha256'
                archiveArtifacts artifacts: 'target/reservations-1.0.0.jar, target/reservations-1.0.0.jar.sha256', fingerprint: true
            }
        }

        stage('Approbation du déploiement') {
            when { branch 'main' }
            steps {
                timeout(time: 1, unit: 'MINUTES') {
                    input message: 'Déployer le JAR reservations-1.0.0 ?', ok: 'Approuver'
                }
            }
        }

        stage('Déploiement et santé') {
            when { branch 'main' }
            steps {
                bat 'start "" /B java -jar %JAR% %PORT%'
                bat 'powershell -NoProfile -Command "Start-Sleep -Seconds 4; $r = Invoke-WebRequest -UseBasicParsing http://127.0.0.1:%PORT%/health; Write-Output (\'HTTP \' + $r.StatusCode + \' \' + $r.Content); if ($r.StatusCode -ne 200) { exit 1 }"'
            }
            post {
                always {
                    bat 'powershell -NoProfile -Command "Get-NetTCPConnection -LocalPort %PORT% -ErrorAction SilentlyContinue | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force }"'
                }
            }
        }
    }
}
