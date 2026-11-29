class unnamedframe; 
    bit [3:0] data;
    bit [7:0] addr;

    function void print();
        $display ("data:%h \t address:%h", data, addr); 
    endfunction
endclass

class namedframe; 
    local string name; // String property
    // local - name is visible only inside this class, cannot be modified externally
    bit [3:0] data; // data property
    bit [7:0] addr; // data property

    function new(string name);
        this.name = name; // this. is the explicit reference to the current class object
        // this.name  -> this. points class property name inside the objects memory
        //name  is the argument passed in the method
        // = links them both
    endfunction
    
    function void print();
        $display ("[%s] \t data:%h \t address:%h", name, data, addr); 
    endfunction
endclass

module tb;
    unnamedframe uf1 = new(); // implicit constructor 
    unnamedframe uf2 = new();

    initial begin
        
        uf1.data = 8;
        uf1.addr = 8'd0;

        uf2.data = 8;
        uf2.addr = 8'd1;

        uf1.print();
        uf2.print();
    end
endmodule


module tb1; 
    namedframe nf1 = new("nf1"); // explicit constructor : Can be used to initalise class properties 
    namedframe nf2 = new ("nf2");
   // namedframe nf1 = new("nf1a"); This is invalid because it DECLARES nf1 a second time in the same scope (duplicate name).
   // Re-assigning without the type, e.g. nf1 = new("nf1a"); inside initial, is legal:
   // the handle simply points to the new object, and the old object is freed automatically.

    initial begin
        //nf1.name = "nframe";
        nf1.data = 10;
        nf1.addr = 8'd2;
        nf1.print();

        nf2.data = 10;
        nf2.addr = 8'd2;
        nf2.print();

         
    end

endmodule


module tb2; 
    namedframe nfarr[0:3];

    initial begin 
        foreach (nfarr[i]) begin 
            nfarr[i] = new ($sformatf ("nfarr[%0d]", i));
            nfarr[i].print();
        end
    end

endmodule