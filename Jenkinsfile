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

        stage('Docker disponible') {
            steps {
                bat 'docker version --format "client {{.Client.Version}} / serveur {{.Server.Version}}"'
            }
        }

        stage('Matrice JDK 17 et 21') {
            parallel {
                stage('JDK 17') {
                    steps {
                        script {
                            def debut = System.currentTimeMillis()
                            bat 'docker rm -f jdk17-%BUILD_NUMBER% 2>nul & docker create --name jdk17-%BUILD_NUMBER% -v m2-cache:/root/.m2 maven:3.9-eclipse-temurin-17 sh -c "cd /work && mvn -B -q clean verify && java -version"'
                            bat 'docker cp . jdk17-%BUILD_NUMBER%:/work'
                            bat 'docker start -a jdk17-%BUILD_NUMBER%'
                            bat 'docker rm -f jdk17-%BUILD_NUMBER%'
                            echo "DUREE JDK 17 : ${(System.currentTimeMillis() - debut) / 1000} s"
                        }
                    }
                }
                stage('JDK 21') {
                    steps {
                        script {
                            def debut = System.currentTimeMillis()
                            bat 'docker rm -f jdk21-%BUILD_NUMBER% 2>nul & docker create --name jdk21-%BUILD_NUMBER% -v m2-cache:/root/.m2 maven:3.9-eclipse-temurin-21 sh -c "cd /work && mvn -B -q clean verify && java -version"'
                            bat 'docker cp . jdk21-%BUILD_NUMBER%:/work'
                            bat 'docker start -a jdk21-%BUILD_NUMBER%'
                            bat 'docker rm -f jdk21-%BUILD_NUMBER%'
                            echo "DUREE JDK 21 : ${(System.currentTimeMillis() - debut) / 1000} s"
                        }
                    }
                }
            }
        }
    }
}
