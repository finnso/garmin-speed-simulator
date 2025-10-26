using Toybox.Lang;
using PhysicsConstants;

class SpeedSmoother {
    
    // Apply exponential smoothing to speed transitions
    // This prevents sudden speed changes and provides more realistic acceleration/deceleration
    static function smoothSpeed(currentSpeed, newSpeed) {
        return (currentSpeed * PhysicsConstants.SMOOTHING_FACTOR_OLD + 
                newSpeed * PhysicsConstants.SMOOTHING_FACTOR_NEW).toFloat();
    }
}

