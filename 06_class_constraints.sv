//constraints can enforce dependencies for randomisation.
//ie for a succeeful randomization, the constraints have to be met if insisted
// In-line constraints become optional.

class constraintclass; 
    local string name;
    rand local bit [7:0] payload[];
    rand       bit [3:0] length;

    constraint min_length{
        length > 0;
    }

    constraint frame_length{
        payload.size() == length;
    }

    function new (string name) ;
        this.name= name;
    endfunction

     function void print();
        $display("[%s]:\tlength=%0d",name, length);
        foreach (payload[i])
            $display("payload[%0d]:\t%h",i,payload[i]);
    endfunction

endclass

module tb; 
    constraintclass cc;
    initial begin 
        cc = new("cc");
        cc.randomize();
        cc.print();
    end
endmodule