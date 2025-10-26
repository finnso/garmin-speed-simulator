using Toybox.Lang;
using Toybox.Math;

class RiderProfile {
    private var weight;           // kg
    private var height;           // cm
    private var bikeWeight;       // kg
    private var bikeProfile;      // BikeProfile instance
    private var wheelsetFactor;   // Cached wheelset factor
    
    // Cached derived values for performance
    private var totalMass;
    private var frontalArea;
    
    function initialize(riderWeight, riderHeight, bikeWt, bikePrf, wheelsetFct) {
        weight = riderWeight;
        height = riderHeight;
        bikeWeight = bikeWt;
        bikeProfile = bikePrf;
        wheelsetFactor = wheelsetFct;
        
        // Pre-compute derived values
        totalMass = (weight + bikeWeight).toFloat();
        frontalArea = calculateFrontalArea();
    }
    
    function getTotalMass() {
        return totalMass;
    }
    
    function getFrontalArea() {
        return frontalArea;
    }
    
    function getBikeProfile() {
        return bikeProfile;
    }
    
    function getWheelsetFactor() {
        return wheelsetFactor;
    }
    
    function getWeight() {
        return weight;
    }
    
    function getHeight() {
        return height;
    }
    
    function getBikeWeight() {
        return bikeWeight;
    }
    
    // Calculate frontal area based on height and bike position
    private function calculateFrontalArea() {
        var heightM = height / 100.0;
        var baseArea = 0.0233 * Math.pow(heightM, 0.725) * Math.pow(weight, 0.425);
        return baseArea * bikeProfile.dragCoefficient;
    }
}

