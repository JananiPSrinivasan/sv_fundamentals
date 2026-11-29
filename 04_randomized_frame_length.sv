class randFrame; 
    local string name;

    bit [7:0] payload [];
    rand local bit [3:0] length;
    bit [3:0] addr;

    function new(string name) ; 
        this.name = name;       
    endfunction

    function void data_rand();
        payload = new[length];
        foreach (payload[i]) begin 
            payload[i] = $urandom_range(1,255);
        end
    endfunction

    // post_randomize() calls data_rand(). Why?
    // randomize() is a built-in method. It automatically calls two optional hooks:
    //   1. pre_randomize()  - runs BEFORE solving. It is empty by default; it does NOT
    //                         clear or randomize anything, it is only for your own setup code.
    //   2. the solver       - picks values for all rand properties (here: length)
    //   3. post_randomize() - runs AFTER solving, ONLY if randomization succeeded.
    //                         Used for work that depends on the new random values.
    // The payload size depends on length, and length only has its new value after the
    // solver runs. That is why data_rand() is called from post_randomize().
    function void post_randomize(); 
        data_rand();
    endfunction

    function void print();
        $display("[%s]:\tlength=%0d",name, length);
        foreach (payload[i])
            $display("payload[%0d]:\t%h",i,payload[i]);
    endfunction

endclass

module tb;
    randFrame rf, rf1, rf2;

    int ok, ok1, ok2;
    initial begin 
        rf = new("rF");
        ok = rf.randomize();
        rf.print();
        rf1 = new("rF1");
        ok1 = rf1.randomize();
        rf1.print();
        rf2 = new("rF2");
        ok2 = rf2.randomize();
        rf2.print();

        if (ok && ok1 && ok2) $display("Success!!");
        else $error("Randomisation Failed") ; 
    end

endmodule