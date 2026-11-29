typedef enum {
    ANY,
    MIN,
    SML,
    MED,
    LRG,
    MAX
} length_mode_t;

class modframe; 
    rand length_mode_t mode;
    rand local bit [3:0] length;
    rand local bit [7:0] payload[];

    constraint frame_length{
        payload.size()==length;
    }

    constraint length_mode{
        mode == ANY -> length inside {[1:15]};
        mode == MIN -> length == 1;
        mode == MAX -> length == 15;
        mode == SML -> length inside {[2:5]};
        mode == MED -> length inside {[6:11]};
        mode == LRG -> length inside {[12:14]};

    }

    function void print() ;
        $display ("length:%0d",length);
        foreach (payload[i]) 
            $display ("payload[%0d]:%0d",i, payload[i]);
    endfunction
endclass

module tb;
    modframe mf, mf1;
    initial begin 
        mf = new();
        mf.randomize();
        mf.print();

        mf1=new();
        mf1.randomize() with {mode == SML;};
        mf1.print();
    end
endmodule
