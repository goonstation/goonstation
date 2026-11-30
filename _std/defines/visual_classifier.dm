#define CLASSIFIER_LABEL_WIDTH 58
#define CLASSIFIER_LABEL_HEIGHT 12
#define CLASSIFIER_GLYPH_WIDTH 6
#define CLASSIFIER_GLITCH_CHANCE 2
#define CLASSIFIER_LABELS_FULL "full"
#define CLASSIFIER_LABELS_HOVER "hover"
#define CLASSIFIER_LABELS_OFF "off"

#define IS_CLASSIFIER_INDEXED_TYPE(path) (ispath(path, /obj/decal/cleanable) || ispath(path, /mob/living/critter) || ispath(path, /obj/critter))
