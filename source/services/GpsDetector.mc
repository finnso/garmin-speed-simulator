using Toybox.Lang;
using Toybox.Activity;

class GpsDetector {
    private var lastGpsState;
    
    function initialize() {
        lastGpsState = false;
    }
    
    // Check if GPS is enabled in the current activity
    // Caches result for the compute cycle
    function isGpsActive(info) {
        var isGpsEnabled = (info has :position && info.position != null) || 
                          (info has :currentLocation && info.currentLocation != null);
        
        lastGpsState = isGpsEnabled;
        Logger.debug("GPS Status - Enabled: " + isGpsEnabled);
        
        return isGpsEnabled;
    }
    
    function getLastGpsState() {
        return lastGpsState;
    }
}

