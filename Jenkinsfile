@Library('jenkins-shared-library') _
pipeline {
    agent {
        label 'linux-agent'
    }

    tools {
        jdk 'Java-21'
        maven 'Maven-3.8.7'
    }

    options {
        timestamps()
        buildDiscarder(logRotator(numToKeepStr: '10'))
        disableConcurrentBuilds()
    }

    environment {
        APP_NAME = 'maven-practice'
        ENVIRONMENT = 'DEV'
        APP_VERSION = '1.0'
    }

    parameters {
        choice(
            name: 'DEPLOY_ENV',
            choices: ['DEV', 'QA', 'PROD'],
            description: 'Select deployment environment'
        )
    }

    stages {
        stage('Checkout') {
            steps {
                echo 'Checking out source code'
            }
        }
	stage('Load Application Configuration') {
    steps {
        script {
            loadAppConfig()
        }
    }
}

        stage('Credentials Demo') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'github-credentials',
                    usernameVariable: 'GIT_USERNAME',
                    passwordVariable: 'GIT_TOKEN'
                )]) {
                    echo 'GitHub credentials loaded successfully'
                    echo "GitHub Username: ${GIT_USERNAME}"
                }
            }
        }

        stage('Secret Text Demo') {
            steps {
                withCredentials([string(
                    credentialsId: 'demo-api-token',
                    variable: 'API_TOKEN'
                )]) {
                    echo 'Secret text credential loaded successfully'
                    echo "API token is available: ${API_TOKEN != ''}"
		    sh 'if [ -n "$API_TOKEN" ]; then echo "Secret is available to shell"; fi'
                }
            }
        }

        stage('Build') {
            steps {
                echo "Application: ${APP_NAME}"
                echo "Environment: ${ENVIRONMENT}"
                echo "Version: ${APP_VERSION}"
                echo "Build Number: ${BUILD_NUMBER}"
                echo "Build ID: ${BUILD_ID}"
                echo "Job Name: ${JOB_NAME}"
                echo "Workspace: ${WORKSPACE}"
                echo "Build URL: ${BUILD_URL}"
                echo "Selected Environment: ${params.DEPLOY_ENV}"

                buildApp('clean compile')
            }
        }
	stage('Verify Trivy on Jenkins Agent') {
    steps {
        sh '''
            echo "Hostname:"
            hostname

            echo "Jenkins user:"
            whoami

            echo "Trivy location:"
            command -v trivy

            echo "Trivy version:"
            trivy --version
        '''
    }
}
    stage('Trivy Vulnerability Scan') {
        steps {
            sh '''
                echo "Starting Trivy filesystem vulnerability scan"

                trivy fs --scanners vuln .

                trivy fs --scanners vuln \
                    --format json \
                    --output trivy-report.json .

                echo "Trivy scan completed"
            '''
        }
    }

stage('Parallel Checks') {
    parallel {
        stage('Unit Tests') {
            steps {
                echo 'Running Unit Tests'
                testApp()
            }
        }

        stage('Environment Check') {
            steps {
                echo 'Checking Java Environment'
                sh 'java -version'
                sh 'mvn -version'
            }
        }
    }
}
	stage('JaCoCo Coverage Report') {
    steps {
        echo 'Generating JaCoCo coverage report'
        sh 'mvn jacoco:report'
        sh 'ls -lh target/site/jacoco/jacoco.xml'
    }
}
	        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQube-Local') {
sh 'mvn org.sonarsource.scanner.maven:sonar-maven-plugin:5.9.0.7382:sonar -Dsonar.projectKey=maven-practice -Dsonar.coverage.jacoco.xmlReportPaths=target/site/jacoco/jacoco.xml'
                }
            }
        }

        stage('Quality Gate') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }

        stage('Package') {
            steps {
                sh 'mvn package'
            }
        }
	stage('Stash Artifacts') {
    steps {
        stash name: 'app-artifact',
              includes: 'target/*.jar'

        echo 'Application artifacts stashed successfully'
    }
}
	stage('Unstash Artifacts') {
    steps {
        unstash 'app-artifact'

        echo 'Application artifacts retrieved successfully'

        sh 'ls -lh target/*.jar'
    }
}
	stage('Archive Artifacts') {
    steps {
        archiveArtifacts artifacts: 'target/*.jar, trivy-report.json', fingerprint: true
    }
}
	        stage('Deploy to DEV') {
            when {
                expression {
                    params.DEPLOY_ENV == 'DEV'
                }
            }
            steps {
                deployApp('DEV')
            }
        }

        stage('Deploy to QA') {
            when {
                expression {
                    params.DEPLOY_ENV == 'QA'
                }
            }
            steps {
                deployApp('QA')
            }
        }

stage('Deploy to PROD') {
    when {
        expression {
            params.DEPLOY_ENV == 'PROD'
        }
    }
    steps {
        script {
            def approver = input(
                message: 'Do you approve deployment to PROD?',
                ok: 'Approve Deployment',
                submitterParameter: 'APPROVED_BY'
            )

            echo "Production deployment approved"
            echo "Deployment approved by: ${approver}"
        }

        deployApp('PROD')
    }
}
 }

    post {
        always {
	    junit 'target/surefire-reports/*.xml'
            echo 'Pipeline execution completed.'
        }

        success {
            echo 'Build successful!'
        }

        failure {
            echo 'Build failed!'
        }

        cleanup {
            echo 'Cleaning up after pipeline execution.'
        }
	unstable {
    	    echo 'Build is unstable. Please check test results.'
        }
	changed {
            echo 'Build status has changed compared to the previous build.'
        }
	aborted {
            echo 'Pipeline was manually aborted!'
        }
    }
}
