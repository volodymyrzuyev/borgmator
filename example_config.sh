eval $(ssh-agent -s)
ssh-add ~/.ssh/testing



hostname='hostname'
serviceName='test'
whatToBackUp='/files/to/backup'

borgUser='borg'
borgServerDomain='your.hostname.com.or.ip'
borgRemotePath='/backup/testing'
