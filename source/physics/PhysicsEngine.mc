using Toybox.Lang;
using Toybox.Math;
using PhysicsConstants;

class PhysicsEngine {
    private var riderProfile;
    private var currentSpeed;
    private var gradient;
    private var ascentRate;
    private var randomFactor;
    
    function initialize(riderPrf, baseGradient, ascentRt) {
        riderProfile = riderPrf;
        currentSpeed = 0.0;
        gradient = baseGradient;
        ascentRate = ascentRt;
        
        // Add random variation (±1%)
        var randomValue = (Math.rand() % 21) - 10;  // Generate number between -10 and 10
        randomFactor = (1.0 + randomValue / 1000.0).toFloat();
    }
    
    function getCurrentSpeed() {
        return currentSpeed;
    }
    
    // Calculate simulated speed based on power and cadence
    function calculateSpeed(power, cadence, elapsedTime) {
        var bikeProfile = riderProfile.getBikeProfile();
        var totalMass = riderProfile.getTotalMass();
        var frontalArea = riderProfile.getFrontalArea();
        
        // Calculate effective gradient with ascent rate variations
        var effectiveGradient = calculateEffectiveGradient(elapsedTime);
        var gradientRad = Math.atan(effectiveGradient / 100.0);
        
        // Iterative approach to find equilibrium speed (reduced from 5 to 3 iterations)
        var testSpeed = currentSpeed;
        
        for (var i = 0; i < PhysicsConstants.PHYSICS_ITERATIONS; i++) {
            var totalResistance = ForceCalculator.calculateTotalResistance(
                testSpeed, frontalArea, totalMass, gradientRad
            );
            
            var powerAtWheel = power * bikeProfile.efficiency;
            var speedValue = (2.0 * powerAtWheel) / totalResistance;
            
            // Ensure we don't take sqrt of negative number
            var newSpeed = (speedValue > 0) ? Math.sqrt(speedValue).toFloat() : 0.0;
            testSpeed = SpeedSmoother.smoothSpeed(testSpeed, newSpeed);
        }
        
        // Add cadence influence with reduced factor
        var cadenceInfluenceFactor = 1.0 + (cadence - 90) * 0.0001;
        testSpeed *= cadenceInfluenceFactor;
        
        // Add random factor to simulate real-world variations
        testSpeed *= randomFactor;
        
        // Smooth transition from previous speed
        currentSpeed = SpeedSmoother.smoothSpeed(currentSpeed, testSpeed);
        
        return currentSpeed;
    }
    
    // Calculate coast down speed when no power is applied
    function calculateCoastDown(elapsedTime) {
        var totalMass = riderProfile.getTotalMass();
        var frontalArea = riderProfile.getFrontalArea();
        
        // Calculate gradient-based forces
        var gradientRad = Math.atan(gradient / 100.0);
        var gravityForce = ForceCalculator.calculateGravityForce(totalMass, gradientRad);
        var rollingResistance = ForceCalculator.calculateRollingResistance(totalMass, gradientRad);
        
        // Calculate resistive forces
        var airResistance = ForceCalculator.calculateAirResistance(currentSpeed, frontalArea);
        var totalResistance = airResistance + rollingResistance + gravityForce;
        
        // Calculate deceleration (F = ma, therefore a = F/m)
        var deceleration = totalResistance / totalMass;
        
        // Calculate new speed (v = u + at)
        // Typical compute cycle is around 1 second
        var timeStep = 1.0;  // seconds
        var newSpeed = currentSpeed - (deceleration * timeStep);
        
        currentSpeed = (newSpeed > 0) ? newSpeed : 0.0;
        return currentSpeed;
    }
    
    // Calculate effective gradient with ascent rate variations
    private function calculateEffectiveGradient(elapsedTime) {
        // Calculate additional gradient variation based on ascent rate
        var timeHours = (elapsedTime % 3600) / 3600.0;  // Convert to fraction of hour
        
        // Create a sine wave variation based on time
        var ascentVariation = Math.sin(2.0 * Math.PI * timeHours);
        
        var ascentGradient = (ascentVariation * ascentRate) / 1000.0;
        
        return gradient + ascentGradient;
    }
    
    // Update settings if they change during activity
    function updateSettings(baseGradient, ascentRt) {
        gradient = baseGradient;
        ascentRate = ascentRt;
    }
}

