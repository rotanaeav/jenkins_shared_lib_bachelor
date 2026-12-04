
//sonarScanV2
def call(Map config = [:]){
    def projectKey = config.projectKey
    def command = config.command
    def version = config.version
    if (!projectKey || !command){
        error "Sonar Scan required Command and Project Key "
    }
     withSonarQubeEnv(credentialsId: 'SONAR_TOKEN',
         installationName: 'sonar-scanner') {
            sh """
                ${command}
            """
        
    }
}