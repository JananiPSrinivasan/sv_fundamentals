// Constraints with dist and inside.
// inside -> value must be one of the listed values/ranges; each is equally likely (uniform, not "normal")
// dist   -> weighted distribution; values not listed are never chosen
// :=     -> EACH value in the range gets the full weight   ([13:15] := 2 -> 2+2+2 = 6 total)
// :/     -> the weight is DIVIDED across the range          ([8:12] :/ 2 -> 0.4 each, 2 total)
// Below: total weight = 3 + 2 + 6 = 11 -> 1-3: 27%, 8-12: 18%, 13-15: 55%, 0 and 4-7: never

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