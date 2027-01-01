/// Maximum air temperature before default lungs start taking damage
#define DEFAULT_LUNG_AIR_TEMP_TOLERANCE_MAX T0C + 66

// The values of these defines are used to update the icons of triage boxes, so make sure they match in triage.dmi!
#define TRIAGE_REMOVE "remove"
#define TRIAGE_MINOR "minor"
#define TRIAGE_DELAYED "delayed"
#define TRIAGE_IMMEDIATE "immediate"
#define TRIAGE_DECEASED "deceased"
#define TRIAGE_UNREVIVABLE "unrevivable"
#define TRIAGE_CLONED "cloned"

/// Health value below which there is a chance to die
#define HEALTH_DEATH_THRESHOLD -100
