using Toybox.Lang;

class BikeProfile {
    var dragCoefficient;
    var wheelRadius;
    var efficiency;
    var bikeType;
    
    // Cached instances for performance
    private static var roadProfile = null;
    private static var ttProfile = null;
    private static var mtbProfile = null;
    
    function initialize(type, dragCoef, wheelRad, eff) {
        bikeType = type;
        dragCoefficient = dragCoef;
        wheelRadius = wheelRad;
        efficiency = eff;
    }
    
    // Factory method with caching - no dictionary lookups at runtime
    static function getBikeProfile(bikeType) {
        if (bikeType.equals("tt")) {
            if (ttProfile == null) {
                ttProfile = new BikeProfile("tt", 0.6, 0.311, 0.95);
            }
            return ttProfile;
        } else if (bikeType.equals("mtb")) {
            if (mtbProfile == null) {
                mtbProfile = new BikeProfile("mtb", 0.9, 0.3429, 0.93);
            }
            return mtbProfile;
        } else {
            // Default to road bike
            if (roadProfile == null) {
                roadProfile = new BikeProfile("road", 0.7, 0.311, 0.95);
            }
            return roadProfile;
        }
    }
    
    // Wheelset factor calculation - moved from getWheelInertia()
    static function getWheelsetFactor(wheelsetType) {
        if (wheelsetType.equals("light")) {
            return 0.9;
        } else if (wheelsetType.equals("heavy")) {
            return 1.1;
        } else {
            return 1.0; // medium is default
        }
    }
}

