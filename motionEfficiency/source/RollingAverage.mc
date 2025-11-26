import Toybox.Lang;

//! A highly performant class for calculating a rolling average using a circular buffer.
//! This class is optimized for use in Connect IQ data fields.
class RollingAverage {
    var BUFFER_SIZE = 30; 

    var buffer as Array<Float>;
    var counter as Integer;      // Tracks the index of the last item written (0 to 29, then wraps).
    var currentSize as Integer;  // Tracks the number of valid items (used for accuracy at startup).

    //! Initializes the circular buffer and control variables.
    function initialize() {
        buffer = new Array<Float>[BUFFER_SIZE];
        for (var i = 0; i < BUFFER_SIZE; i++) {
            buffer[i] = 0.0; // Initialize with 0.0 to allow clean summation
        }
        
        // Counter starts at -1 so the first call to add() sets it to 0.
        counter = -1; 
        currentSize = 0; 
    }

    //! Adds a new data point to the circular buffer. This function is designed to be 
    //! fast and efficient, called typically once per second.
    //! @param value The instantaneous value (e.g., power or heart rate).
    function add(value as Numeric) as Void {
        // 1. Move the counter to the next position.
        counter++; 

        // 2. Write the value to the correct index, handling the circular wrap-around.
        buffer[counter % BUFFER_SIZE] = value.toFloat();

        // 3. Track current size until the buffer is full.
        if (currentSize < BUFFER_SIZE) {
            currentSize++;
        }
    }

    //! Calculates the rolling average over the specified window size.
    //! @param over The requested window size (e.g., 30 for 30 seconds). Must be <= BUFFER_SIZE.
    //! @return The calculated accurate average as a Float.
    public function getAverage(over as Integer) as Float {
        if (currentSize == 0) {
            return 0.0;
        }

        // CRITICAL: Determine the actual number of values to sum. 
        // This ensures accuracy during the first N seconds when the buffer is still filling up.
        var count = (over > currentSize) ? currentSize : over;

        // SUMMATION: Loop backward 'count' times from the last added value.
        var sum = 0.0;
        for (var i = 0; i < count; i++) {
            // ROBUST INDEXING: Adding BUFFER_SIZE guarantees the numerator is positive before 
            // the modulo operation, preventing negative index errors in Monkey C.
            var index = (counter - i + BUFFER_SIZE) % BUFFER_SIZE;
            sum += buffer[index];
        }

        // DIVISION: Divide the sum only by the number of valid values we actually summed.
        return sum / count; 
    }
}