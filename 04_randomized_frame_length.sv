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

    // the post randomisation calls the data rand. why?
    // First the instance create has to randomise the property 
    // Randomise is an inbuilt function which will implicitly call two other methods
    // pre_randomise and post_randomise
    // Pre-Randomise runs as soon as the randomise function is called, to clear the exisiting states and randomise the data member based on the conditions given here
    // after pre-randomise, the randomise function runs
    // then post_randomise runs, to display if the randomization was successful and run any other dependencies
    // In this case, the payload depends on the length and the length is to be randomized first. 
    // That is why the function data_rand() is called in post_randomise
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