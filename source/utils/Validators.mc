using Toybox.Lang;
using PhysicsConstants;

class Validators {
    
    // Validate power value
    static function isValidPower(power) {
        if (power == null || power.toString().equals("NaN")) {
            return false;
        }
        return power > 0 && power < PhysicsConstants.MAX_POWER;
    }
    
    // Validate cadence value
    static function isValidCadence(cadence) {
        if (cadence == null || cadence.toString().equals("NaN")) {
            return false;
        }
        return cadence > 0 && cadence < PhysicsConstants.MAX_CADENCE;
    }
    
    // Clamp speed to realistic range
    static function clampSpeed(speed) {
        if (speed > PhysicsConstants.MAX_SPEED) {
            return PhysicsConstants.MAX_SPEED;
        } else if (speed < PhysicsConstants.MIN_SPEED) {
            return PhysicsConstants.MIN_SPEED;
        }
        return speed;
    }
    
    // Clamp gradient to realistic range
    static function clampGradient(gradient) {
        if (gradient > PhysicsConstants.MAX_GRADIENT) {
            return PhysicsConstants.MAX_GRADIENT;
        } else if (gradient < PhysicsConstants.MIN_GRADIENT) {
            return PhysicsConstants.MIN_GRADIENT;
        }
        return gradient;
    }
}

