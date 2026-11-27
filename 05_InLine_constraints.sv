// randomised frame code generates a frame length of zero which is not appreciated.
// use a simple restriction o in-line constraint to solve that
// main objective is to write a class with post_randomise payload of random length
// the length shall not be zero


class inline_constraints; 
    local string name;

    bit[7:0] payload[];
    rand local bit  [3:0] length;
// 1. Instance name
    function new(string name); 
        this.name = name;
    endfunction
// 2. use a post_randomise call to pool the randomised length to the payload

    function void post_randomize(); 
        populate_payload();
    endfunction
// 3. create a random function to populate the payload.

    function void populate_payload();
        payload = new[length];
        foreach (payload[i])
        begin
            payload[i]=$urandom;
        end
    endfunction

// print function to display

    function void print();
        $display("[%s]:\tlength=%0d",name, length);
        foreach (payload[i])
            $display("payload[%0d]:\t%0D",i,payload[i]);
    endfunction
endclass

module tb; 
    inline_constraints inc, inc1;
    initial begin 
        inc= new("inc");
        inc.randomize() with {length > 9; };
        inc.print();
        inc1= new("inc");
        inc1.randomize() with {length > 0; };
        inc1.print();
    end
endmodule