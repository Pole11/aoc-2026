IVERILOG = iverilog
VVP      = vvp
GTKWAVE  = gtkwave

TOP      = top.v
TB       = tb_top.v
SIM      = simulation
WAVE     = wave.vcd

.PHONY: all compile run wave clean

all: compile run wave

compile:
	$(IVERILOG) -g2012 -o $(SIM) $(TOP) $(TB)

run:
	$(VVP) $(SIM)

wave:
	$(GTKWAVE) $(WAVE) &

clean:
	rm -f $(SIM) $(WAVE)
