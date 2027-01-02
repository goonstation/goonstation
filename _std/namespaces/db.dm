/// Namespace for the various record databases. This will eventually act as a namespace for the default setup paths for these databases.
CREATE_NAMESPACE(DB)

ADD_TO_NAMESPACE(DB)(var/const/GENERAL	= "/mnt/control/general")
ADD_TO_NAMESPACE(DB)(var/const/MEDICAL	= "/mnt/control/medical")
ADD_TO_NAMESPACE(DB)(var/const/SECURITY	= "/mnt/control/security")
ADD_TO_NAMESPACE(DB)(var/const/BANK		= "/mnt/control/bank")
ADD_TO_NAMESPACE(DB)(var/const/DISEASE	= "/mnt/control/disease")
ADD_TO_NAMESPACE(DB)(var/const/TICKETS	= "/mnt/control/tickets")
ADD_TO_NAMESPACE(DB)(var/const/FINES	= "/mnt/control/fines")
ADD_TO_NAMESPACE(DB)(var/const/ARRESTS	= "/mnt/control/arrests")
