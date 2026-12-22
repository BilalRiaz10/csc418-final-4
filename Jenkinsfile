pipeline {
    agent any

    environment {
        IMAGE_NAME = 'shopcalc'
        CONTAINER_NAME = 'shopcalc-4'
        APP_PORT = '8004'
    }

    stages {
        stage('Build') {
            steps {
                sh 'mvn clean'
            }
        }

        stage('Test') {
            steps {
                sh 'mvn test'
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Package') {
            steps {
                sh 'mvn package -DskipTests'
                archiveArtifacts artifacts: 'target/*.jar',
                                 fingerprint: true
            }
        }

        stage('Docker Build') {
            steps {
                sh 'docker build -t shopcalc:${BUILD_NUMBER} .'
            }
        }

        stage('Approval') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    input message: 'Approve ShopCalc deployment?'
                }
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                docker rm -f shopcalc-4 || true
                docker run -d --name shopcalc-4 \
                  -p 8004:8080 \
                  -e REG_NO=FA23-BSE-004 \
                  shopcalc:${BUILD_NUMBER}
                '''
            }
        }

        stage('Smoke Test') {
            steps {
                sh '''
                sleep 5
                test "$(curl -s "http://localhost:8004/score?x=1")" = "10"
                test "$(curl -s "http://localhost:8004/score?x=5")" = "34"
                '''
            }
        }
    }

    post {
        success {
            echo 'ShopCalc deployment successful!'
        }
        failure {
            echo 'ShopCalc pipeline failed!'
        }
        always {
            sh 'docker image prune -f'
        }
    }
}