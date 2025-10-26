using Toybox.Lang;
using Toybox.Math;
using PhysicsConstants;

class ForceCalculator {
    
    // Calculate air resistance force
    // F_air = 0.5 * ρ * A * v²
    static function calculateAirResistance(speed, frontalArea) {
        return 0.5 * PhysicsConstants.AIR_DENSITY * frontalArea * speed * speed;
    }
    
    // Calculate rolling resistance force
    // F_roll = C_rr * F_normal
    static function calculateRollingResistance(mass, gradientRadians) {
        var normalForce = mass * PhysicsConstants.GRAVITY * Math.cos(gradientRadians);
        return PhysicsConstants.ROLLING_COEFFICIENT * normalForce;
    }
    
    // Calculate gravity force component along the slope
    // F_gravity = m * g * sin(θ)
    static function calculateGravityForce(mass, gradientRadians) {
        return mass * PhysicsConstants.GRAVITY * Math.sin(gradientRadians);
    }
    
    // Calculate total resistance force
    static function calculateTotalResistance(speed, frontalArea, mass, gradientRadians) {
        var airResistance = calculateAirResistance(speed, frontalArea);
        var rollingResistance = calculateRollingResistance(mass, gradientRadians);
        var gravityForce = calculateGravityForce(mass, gradientRadians);
        
        var totalResistance = airResistance + rollingResistance + gravityForce;
        
        // Ensure minimum resistance to prevent division by zero
        if (totalResistance <= 0.0) {
            totalResistance = 0.01;
        }
        
        return totalResistance;
    }
}

