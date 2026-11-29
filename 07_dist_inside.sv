// Constraints with dist and inside.
// inside -> normal distribuition with occurance of repeat is one
// dist, -> normal distribution if weights not mentioned. 
// := all values get equal weight
// :/  the weight gets equally divided for  all in the given range

class constraints_ins_dist;
    rand local bit [3:0] length;
    rand local bit [7:0] payload[];

    constraint valid_length{
        // length inside {1,2,3,[8:12]}; 
        // !(length inside {0,4});
        length dist {
            [1:3] := 1,
            [8:12] :/ 2,
            [13:15] := 2}; 

    }

    constraint frame_length{
        payload.size() == length;
    }  

    function void print();
        $display("length=%0d", length);
        foreach (payload[i])
            $display("payload[%0d]:\t%0d",i,payload[i]);
    endfunction

endclass

module tb;
    constraints_ins_dist cid;
    initial begin 
        cid = new();
        cid.randomize();
        cid.print();
    end

endmodule