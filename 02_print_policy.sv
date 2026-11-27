typedef enum {HEX, BIN, DEC} pp_t;

class print_policy; 
    local string name;
    bit [3:0] data;
    bit [3:0] addr;

    function new(string name); 
        this.name=name;
    endfunction

    function void print(input pp_t pp=HEX); 
        $display ("[%s]: ",name);
        case (pp) 
            HEX: $display("addr:\t%h, \t data:\t%h",addr,data);
            BIN: $display("addr:\t%b, \t data:\t%b",addr,data);
            DEC: $display("addr:\t%d, \t data:\t%d",addr,data);
        endcase;

    endfunction

endclass

module tb;
    print_policy frame1 = new("frame1");
    
    initial begin
        
        frame1.data = 10;
        frame1.addr = 1;
        frame1.print();
        frame1.print(DEC);
        frame1.print(BIN);
    end
endmodule