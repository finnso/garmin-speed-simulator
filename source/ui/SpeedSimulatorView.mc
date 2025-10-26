using Toybox.WatchUi;
using Toybox.System;
using Toybox.Graphics;
using Toybox.Activity;
using Toybox.Lang;

class SpeedSimulatorView extends WatchUi.DataField {
    // Service dependencies
    private var settingsManager;
    private var physicsEngine;
    private var fitRecorder;
    private var gpsDetector;
    
    // Cached references for performance
    private var riderProfile;
    
    // State tracking
    private var totalDistance;
    private var lastComputeTime;
    private var currentSpeed;
    private var isSimulatorActive;
    
    function initialize() {
        DataField.initialize();
        
        // Initialize services
        settingsManager = SettingsManager.getInstance();
        gpsDetector = new GpsDetector();
        
        // Initialize state
        totalDistance = 0.0;
        lastComputeTime = null;
        currentSpeed = 0.0;
        isSimulatorActive = false;
        
        // Build rider profile with cached bike profile and wheelset factor
        initializeRiderProfile();
        
        // Initialize physics engine with rider profile
        var settings = settingsManager.getSettings();
        physicsEngine = new PhysicsEngine(
            riderProfile,
            settings["gradient"],
            settings["ascentRate"]
        );
        
        // FIT recorder will be initialized in compute() after GPS check
        fitRecorder = null;
    }
    
    // Build rider profile from settings
    private function initializeRiderProfile() {
        var settings = settingsManager.getSettings();
        
        // Get cached bike profile (no dictionary lookup)
        var bikeProfile = BikeProfile.getBikeProfile(settings["bikeType"]);
        
        // Get wheelset factor (no dictionary creation)
        var wheelsetFactor = BikeProfile.getWheelsetFactor(settings["wheelset"]);
        
        // Create rider profile with cached values
        riderProfile = new RiderProfile(
            settings["weight"],
            settings["height"],
            settings["bikeWeight"],
            bikeProfile,
            wheelsetFactor
        );
    }
    
    // Render the UI
    function onUpdate(dc) {
		// Clear the background inside the datafield slot
		dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_WHITE);
		dc.clear();
		
		// Get display dimensions of the current datafield slot
		var width = dc.getWidth();
		var height = dc.getHeight();
		
		// Determine simulation status
		var simulationStatus = isSimulatorActive ? "ON" : "OFF";
		var statusColor = isSimulatorActive ? Graphics.COLOR_GREEN : Graphics.COLOR_RED;
		
		// Choose fonts using width/height heuristics so text fits available space
		var labelFont = chooseLabelFont(width, height);
		var statusFont = chooseStatusFont(height);
		var valueFont = chooseValueFont(width, height);
		
		// Always show title; show value when active. Positions are fixed ratios
		var showTitle = true;
		var showValue = true;
		
		var yTitle = (height * 0.22).toNumber();
		var yStatus = (height * 0.50).toNumber();
		var yValue = (height * 0.78).toNumber();
		
		// Title (omitted on very small slots)
		if (showTitle) {
			dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
				dc.drawText(
					width / 2,
					yTitle,
					labelFont,
					"Speed simulation",
				Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
				);
		}
		
		// Status (ON/OFF)
		dc.setColor(statusColor, Graphics.COLOR_TRANSPARENT);
		 dc.drawText(
			width / 2,
			yStatus,
			statusFont,
			simulationStatus,
			Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
		 );
		
		// Speed value (if active)
		if (isSimulatorActive && showValue) {
			var speedDisplayValue = formatSpeed(currentSpeed);
			dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
			dc.drawText(
				width / 2,
				yValue,
				valueFont,
				speedDisplayValue,
				Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
			);
		}
    }
    
    // Main compute method - called once per second
    function compute(info) {
        // Check GPS state
        var isGpsEnabled = gpsDetector.isGpsActive(info);
        
        // Initialize FIT recorder on first compute (after knowing GPS state)
        if (fitRecorder == null) {
            fitRecorder = new FitRecorder(self, !isGpsEnabled);
        }
        
        // If GPS is enabled, don't simulate speed
        if (isGpsEnabled) {
            isSimulatorActive = false;
            Logger.debug("GPS active - Speed simulation disabled");
            return null;  // Let device use GPS speed
        }
        
        // Get sensor data
        var power = info.currentPower;
        var cadence = info.currentCadence;
        
        Logger.debug("Sensor Data - Power: " + power + "W, Cadence: " + cadence + "rpm");
        
        // Validate sensor data
        if (!Validators.isValidPower(power) || !Validators.isValidCadence(cadence)) {
            // No valid power/cadence, calculate coast down
            if (currentSpeed > 0) {
                var elapsedTime = info.elapsedTime != null ? info.elapsedTime : 0;
                currentSpeed = physicsEngine.calculateCoastDown(elapsedTime);
                currentSpeed = Validators.clampSpeed(currentSpeed);
            }
            
            Logger.debug("No valid power/cadence - coast down speed: " + currentSpeed.format("%.1f") + " m/s");
        } else {
            // Calculate speed from power and cadence
            var elapsedTime = info.elapsedTime != null ? info.elapsedTime : 0;
            currentSpeed = physicsEngine.calculateSpeed(power, cadence, elapsedTime);
            currentSpeed = Validators.clampSpeed(currentSpeed);
            
            Logger.debug("Simulated Speed: " + currentSpeed.format("%.1f") + " m/s");
        }
        
        // Update distance if we have valid speed and time
        if (currentSpeed > 0 && info.timerTime != null) {
            updateDistance(currentSpeed, info.timerTime);
        }
        
        // Record to FIT file (only if GPS is disabled)
        fitRecorder.recordSpeed(currentSpeed);
        fitRecorder.recordDistance(totalDistance);
        
        isSimulatorActive = true;
        return currentSpeed;
    }
    
    // Calculate distance traveled since last compute
    private function updateDistance(speed, currentTime) {
        if (lastComputeTime != null && currentTime != null) {
            var timeDiff = (currentTime - lastComputeTime).toFloat();
            
            // Convert to seconds if in milliseconds
            if (timeDiff > 1000) {
                timeDiff = timeDiff / 1000.0;
            }
            
            // Calculate distance (speed * time)
            var distanceDelta = speed * timeDiff;
            totalDistance += distanceDelta;
        }
        lastComputeTime = currentTime;
    }
    
    // Format speed based on system units
    private function formatSpeed(speed) {
        var deviceSettings = System.getDeviceSettings();
        
        if (deviceSettings.distanceUnits == System.UNIT_METRIC) {
            return (speed * 3.6).format("%.1f") + " km/h";
        } else {
            return (speed * 2.23694).format("%.1f") + " mph";
        }
    }

	// Choose a font that scales with the slot height.
	// level 0 = base, level 1 = one step larger when possible.
	private function chooseFont(slotHeight, level) {
		var font;
		if (slotHeight < 45) {
			font = Graphics.FONT_TINY;
		} else if (slotHeight < 80) {
			font = Graphics.FONT_SMALL;
		} else if (slotHeight < 140) {
			font = Graphics.FONT_MEDIUM;
		} else {
			font = Graphics.FONT_LARGE;
		}
		
		// Try to bump up one step for emphasized text when space allows
		if (level > 0) {
			if (font == Graphics.FONT_TINY) {
				font = Graphics.FONT_SMALL;
			} else if (font == Graphics.FONT_SMALL) {
				font = Graphics.FONT_MEDIUM;
			} else if (font == Graphics.FONT_MEDIUM) {
				font = Graphics.FONT_LARGE;
			}
		}
		return font;
	}

	// Choose a label font that fits width and height constraints
	private function chooseLabelFont(slotWidth, slotHeight) {
		// Prefer readability but avoid truncation on narrow widths
		if (slotWidth < 120 || slotHeight < 55) { return Graphics.FONT_TINY; }
		if (slotWidth < 160 || slotHeight < 90) { return Graphics.FONT_SMALL; }
		if (slotHeight < 160) { return Graphics.FONT_MEDIUM; }
		return Graphics.FONT_LARGE;
	}

	// Choose a value font respecting width for strings like "99.9 km/h"
	private function chooseValueFont(slotWidth, slotHeight) {
		if (slotWidth < 110 || slotHeight < 60) { return Graphics.FONT_TINY; }
		if (slotWidth < 150 || slotHeight < 90) { return Graphics.FONT_SMALL; }
		if (slotHeight < 160) { return Graphics.FONT_MEDIUM; }
		return Graphics.FONT_LARGE;
	}

	// Choose a status font with extra caution on short slots
	private function chooseStatusFont(slotHeight) {
		if (slotHeight < 55) { return Graphics.FONT_TINY; }
		if (slotHeight < 90) { return Graphics.FONT_SMALL; }
		if (slotHeight < 160) { return Graphics.FONT_MEDIUM; }
		return Graphics.FONT_LARGE;
	}
}

