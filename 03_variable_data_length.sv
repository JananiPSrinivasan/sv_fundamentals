// variable data lenght helps us to create a packet of different payload size.
// each payload is 8 bit and there can be 4 bytes of total length. how do we do that


// new is SystemVerilog’s runtime memory allocator—a single keyword that carves out space in memory at runtime, changing its behavior based on the syntax attached to it.
// Here is the clean summary of how its three forms work:

// Syntax	Operation	What It Does in Memory
// new(...) (or new)
// 	Class Constructor	Allocates memory for a new class object and runs its function new setup code.
// new
// 	Dynamic Array Allocator	Allocates a specified number of contiguous memory slots for a dynamic array's elements.
// new <handle>
// 	Shallow Copy	Allocates a duplicate class object and copies the top-level property values from <handle> into it.

class variable_data_length; 
    local string name;

    bit [3:0] length; // maximum length of the payload is 15 (not 16 because 0 means empty payload)
    bit [7:0] payload []; // the size of payload is 1 byte = 8 bits
    // the size can be random and can be assigned by dynamic array
    // the size is not alloted here. once the memory is created for the object with the new constructor
    // then assigne that back to the size of the payload

    function new(string name, bit [3:0] length);
        this.name = name;
        this.length = length;

        // we have the length now, use it to create a memory space for payload
        payload = new[length]; // new here is a dynamic memory allocator. notice the []
        
        foreach (payload[i]) begin 
            payload[i]= $urandom_range(1,255);
        end

        // payload tells that the data is to be sent in bytes,
        // if user enters length is 4, it is indicated that 4 bytes of data is expected
        // provided (0 is not in payload)
        // ) can be neglected from the range by $urandom_range(1,255)


    endfunction

    function void print();
        $display ("[%s]:\tlength:%h ",name,length); 
        foreach (payload[i])
            $display ("payload[%0d]:%h",i,payload[i]);
    endfunction

endclass

module tb; 
    variable_data_length vdl;
    variable_data_length vdl1;
    initial begin
        vdl = new("vdl", 4);
        vdl.print();
        vdl1 = new("vdl1", 15);
        vdl1.print();

    end

endmodule