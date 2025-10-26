using Toybox.Test;
using Toybox.Lang;

(:test)
class ValidatorsTest {
    
    // Test valid power values
    (:test)
    function testValidPower(logger) {
        Test.assert(Validators.isValidPower(100));
        Test.assert(Validators.isValidPower(200));
        Test.assert(Validators.isValidPower(500));
        
        logger.debug("Valid power values accepted");
        
        return true;
    }
    
    // Test invalid power values
    (:test)
    function testInvalidPower(logger) {
        Test.assert(!Validators.isValidPower(null));
        Test.assert(!Validators.isValidPower(0));
        Test.assert(!Validators.isValidPower(-50));
        Test.assert(!Validators.isValidPower(3500));  // > MAX_POWER
        
        logger.debug("Invalid power values rejected");
        
        return true;
    }
    
    // Test valid cadence values
    (:test)
    function testValidCadence(logger) {
        Test.assert(Validators.isValidCadence(60));
        Test.assert(Validators.isValidCadence(90));
        Test.assert(Validators.isValidCadence(120));
        
        logger.debug("Valid cadence values accepted");
        
        return true;
    }
    
    // Test invalid cadence values
    (:test)
    function testInvalidCadence(logger) {
        Test.assert(!Validators.isValidCadence(null));
        Test.assert(!Validators.isValidCadence(0));
        Test.assert(!Validators.isValidCadence(-10));
        Test.assert(!Validators.isValidCadence(250));  // > MAX_CADENCE
        
        logger.debug("Invalid cadence values rejected");
        
        return true;
    }
    
    // Test speed clamping
    (:test)
    function testClampSpeed(logger) {
        // Normal speed should pass through
        Test.assertEqual(Validators.clampSpeed(10.0), 10.0);
        
        // Negative speed should clamp to 0
        Test.assertEqual(Validators.clampSpeed(-5.0), 0.0);
        
        // Excessive speed should clamp to MAX_SPEED
        var clamped = Validators.clampSpeed(50.0);
        Test.assert(clamped <= 30.0);  // MAX_SPEED is 30.0
        
        logger.debug("Speed clamping works correctly");
        
        return true;
    }
    
    // Test gradient clamping
    (:test)
    function testClampGradient(logger) {
        // Normal gradient should pass through
        Test.assertEqual(Validators.clampGradient(5.0), 5.0);
        
        // Excessive positive gradient should clamp to MAX_GRADIENT
        var clampedUp = Validators.clampGradient(60.0);
        Test.assert(clampedUp <= 45.0);  // MAX_GRADIENT is 45.0
        
        // Excessive negative gradient should clamp to MIN_GRADIENT
        var clampedDown = Validators.clampGradient(-60.0);
        Test.assert(clampedDown >= -45.0);  // MIN_GRADIENT is -45.0
        
        logger.debug("Gradient clamping works correctly");
        
        return true;
    }
}

