KOTLIN_COMPILER ?= kotlinc

SRC_DIR   = src/main/kotlin
RES_DIR   = src/main/resources
CLASS_DIR = build/classes
BIN_DIR   = bin
APP_NAME  := $(notdir $(CURDIR))
JAR_FILE  = $(BIN_DIR)/$(APP_NAME).jar

# Collect sources and resources
KOTLIN_FILES := $(shell find $(SRC_DIR) -name "*.kt")
RESOURCES    := $(shell find $(RES_DIR) -type f 2>/dev/null)

.PHONY: all build run clean update-resources

all: run



CLASS_STAMP = $(CLASS_DIR)/.compiled


$(CLASS_STAMP): $(KOTLIN_FILES)
	@echo "Compiling Kotlin classes..."
	@mkdir -p $(CLASS_DIR)
	@$(KOTLIN_COMPILER) $(KOTLIN_FILES) -d $(CLASS_DIR)
	@touch $(CLASS_STAMP)




# Compile Kotlin -> class files (only if .kt changed)
$(CLASS_DIR): $(KOTLIN_FILES)
	@echo "Compiling Kotlin classes..."
	@mkdir -p $(CLASS_DIR)
	@$(KOTLIN_COMPILER) $(KOTLIN_FILES) -d $(CLASS_DIR)

# Build the runnable JAR (depends on classes + resources)

$(JAR_FILE): $(CLASS_STAMP) $(RESOURCES) | $(BIN_DIR)
	@echo "Creating runnable JAR..."
	@rm -f $(JAR_FILE)
	@jar cfe $(JAR_FILE) com.example.MainKt -C $(CLASS_DIR) .
ifneq ("$(RESOURCES)","")
	@echo "Adding resources..."
	@jar uf $(JAR_FILE) -C $(RES_DIR) .
endif

# Run the app
run: $(JAR_FILE)
	@echo "Running $(APP_NAME)..."
	@java -jar $(JAR_FILE)

# Just update resources without recompiling Kotlin
update-resources: $(RESOURCES)
	@echo "Updating resources in JAR..."
	@jar uf $(JAR_FILE) -C $(RES_DIR) .

# Ensure bin dir exists
$(BIN_DIR):
	@mkdir -p $(BIN_DIR)

# Clean everything
clean:
	@echo "Cleaning up..."
	@rm -rf $(CLASS_DIR) $(BIN_DIR)
