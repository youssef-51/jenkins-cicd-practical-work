pipeline {
    agent any

    options {
        skipDefaultCheckout()
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Vérification Maven') {
            steps {
                script {
                    if (isUnix()) {
                        sh 'mvn -B clean verify'
                    } else {
                        bat 'mvn -B clean verify'
                    }
                }
            }
            post {
                always {
                    junit 'target/surefire-reports/TEST-*.xml'
                }
                success {
                    recordCoverage(
                        tools: [[parser: 'JACOCO', pattern: 'target/site/jacoco/jacoco.xml']],
                        id: 'jacoco',
                        name: 'Couverture JaCoCo'
                    )
                }
            }
        }

        stage('Analyse SonarQube') {
            steps {
                withSonarQubeEnv('sonarqube-local') {
                    script {
                        def cmd = 'mvn -B org.sonarsource.scanner.maven:sonar-maven-plugin:sonar -Dsonar.projectKey=reservations -Dsonar.coverage.jacoco.xmlReportPaths=target/site/jacoco/jacoco.xml'
                        if (isUnix()) { sh cmd } else { bat cmd }
                    }
                }
            }
        }

        stage('Quality Gate') {
            steps {
                withSonarQubeEnv('sonarqube-local') {
                    bat 'powershell -NoProfile -ExecutionPolicy Bypass -File scripts\\quality-gate.ps1'
                }
            }
        }
    }
}