using Toybox.Lang;
using Toybox.WatchUi;
using Toybox.FitContributor;
using PhysicsConstants;

class FitRecorder {
    private var speedField;
    private var distanceField;
    private var ascentField;
    private var isGpsDisabled;
    private var dataField;
    
    function initialize(dataFieldInstance, gpsDisabled) {
        dataField = dataFieldInstance;
        isGpsDisabled = gpsDisabled;
        
        // Only create fields if GPS is disabled
        // This prevents overwriting native GPS data
        if (isGpsDisabled) {
            createFields();
        }
    }
    
    // Create FIT contributor fields
    private function createFields() {
        // Create speed field mapped to the native FIT speed field
        // Note: The second parameter is a developer field id (local),
        // so we keep it small (0) and map to native via :nativeNum.
        speedField = dataField.createField(
            "speed",
            0,
            FitContributor.DATA_TYPE_UINT16,
            { :mesgType => FitContributor.MESG_TYPE_RECORD,
              :units => "m/s",
              :scale => 1000,
              :nativeNum => PhysicsConstants.SPEED_NATIVE_NUM }
        );
        
        Logger.debug("Speed field mapped to native 'speed'");
        
        // Distance field
        distanceField = dataField.createField(
            "distance",
            PhysicsConstants.DISTANCE_NATIVE_NUM,
            FitContributor.DATA_TYPE_FLOAT,
            { :mesgType => FitContributor.MESG_TYPE_RECORD,
              :units => "m",
              :nativeNum => PhysicsConstants.DISTANCE_NATIVE_NUM }
        );
        
        //Logger.debug("Distance field created");
        
        // Ascent field (optional, not currently used)
       // ascentField = dataField.createField(
       //     "ascent",
       //     2,
       //     FitContributor.DATA_TYPE_FLOAT,
       //     { :mesgType => FitContributor.MESG_TYPE_RECORD,
       //       :units => "m",
       //       :nativeNum => PhysicsConstants.ASCENT_NATIVE_NUM }
       // );
        
        //Logger.debug("Ascent field created");
    }
    
    // Record speed to FIT file (only if GPS is disabled)
    function recordSpeed(speed) {
        if (!isGpsDisabled) {
            Logger.debug("GPS active - speed not recorded to FIT");
            return;
        }
        
        if (speedField != null) {
            speedField.setData(speed);
            Logger.debug("Speed data written to FIT file: " + speed.format("%.2f") + " m/s");
        } else {
            Logger.debug("Warning: speedField is null");
        }
    }
    
    // Record distance to FIT file (only if GPS is disabled)
    function recordDistance(distance) {
        if (!isGpsDisabled) {
            Logger.debug("GPS active - distance not recorded to FIT");
            return;
        }
        
        if (distanceField != null) {
            distanceField.setData(distance);
            Logger.debug("Distance data written to FIT file: " + distance.format("%.2f") + " m");
        } else {
            Logger.debug("Warning: distanceField is null");
        }
    }
    
    // Update GPS state (call if GPS state changes during activity)
    function updateGpsState(gpsDisabled) {
        if (isGpsDisabled != gpsDisabled) {
            isGpsDisabled = gpsDisabled;
            
            // If GPS was enabled and now disabled, create fields
            if (isGpsDisabled && speedField == null) {
                createFields();
            }
        }
    }
}

