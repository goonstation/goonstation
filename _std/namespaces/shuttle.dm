CREATE_NAMESPACE(SHUTTLE)

// Flee!
CREATE_NAMESPACE(SHUTTLE, ESCAPE)

/// The minimum shift time before a shuttle can be called no matter the mode
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE)(var/const/MINIMUM_SHIFT_CALL_TIME = (10 MINUTES))
/// Must have more than this amount of time remaining to recall the shuttle before it arrives to station
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE)(var/const/MINIMUM_RECALL_TIME_LEFT = (2 MINUTES))

/// Duration the escape shuttle takes to go from origin to station
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE)(var/const/ENROUTE_STATION_DURATION = (6 MINUTES))
/// Duration the escape shuttle stays docked with the station
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE)(var/const/DOCKED_STATION_DURATION = (2 MINUTES))
/// Duration the escape shuttle takes to go from station to terminus
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE)(var/const/ENROUTE_TERMINUS_DURATION = (2 MINUTES))

/// Maximum amount of signal loss before (re)calling the shuttle runs into signal interference
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE)(var/const/SIGNAL_LOSS_MAX = 75)

/// Represents the in-universe sequence of the escape shuttle from origin, to station, to terminus.
CREATE_NAMESPACE(SHUTTLE, ESCAPE, LOCATION)
/// Shuttle location not set. What? :iiam:
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, LOCATION)(var/const/UNKNOWN = 0)
/// Shuttle is docked at its origin (usually Earth)
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, LOCATION)(var/const/AWAITING_CALL = 1)
/// Shuttle has been recalled to its origin
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, LOCATION)(var/const/RECALL_ORIGIN = 2)
/// Shuttle is en route to the station
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, LOCATION)(var/const/ENROUTE_STATION = 3)
/// Shuttle is docked at the station
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, LOCATION)(var/const/DOCKED_STATION = 4)
/// Shuttle is en route to the rendezvous point
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, LOCATION)(var/const/ENROUTE_TERMINUS = 5)
/// Shuttle is docked at its final destination
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, LOCATION)(var/const/DOCKED_TERMINUS = 6)

/// signal coordination between comdish and dataterm program
CREATE_NAMESPACE(SHUTTLE, ESCAPE, SIG_REPLY)
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, SIG_REPLY)(var/const/CALLED = "SHUTL_E_SEN")
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, SIG_REPLY)(var/const/REJECTED = "SHUTL_E_DIS")
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, SIG_REPLY)(var/const/RECALLED = "SHUTL_E_RET")

/// defines for shuttle announcements. Each stage progresses to the next.
CREATE_NAMESPACE(SHUTTLE, ESCAPE, SEQUENCE)
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, SEQUENCE)(var/const/START = 0)
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, SEQUENCE)(var/const/ANNOUNCE = 1)
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, SEQUENCE)(var/const/CHARGE = 2)
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, SEQUENCE)(var/const/ENGAGE = 3)
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, SEQUENCE)(var/const/IGNITION = 4)
ADD_TO_NAMESPACE(SHUTTLE, ESCAPE, SEQUENCE)(var/const/FINAL = 5)
