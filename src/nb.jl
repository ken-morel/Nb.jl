function Tab(; tab::EditorTab)
    nb = tab.notebook
    entry = Reactant("")
    runcell = (c) -> @async run!(nb, c)
    return efus"""

    CellOutput(id)
      HBox
        Label text=(string(id))
        Frame margin=10 expand=(false, true)
          OutputView output=(nb.outputs[id])
    end
    Cell(cell)
      Box margin=(5, 0)
        BoxFrame box:orient=O_V box:margin=10
          HBox
            Label text=(string(cell.id)) margin=(0, 10, 0, 0)
            Entry text=(cell.content) expand=(false, true)
            Switched value=(cell.running)
              builder(running)
                if running
                  Spinner margin=10
                else
                  Button text="run" onclick=() -> (runcell(cell)) margin=(0, 0, 0, 5)
                end
              end
          Keyed deps=([cell.output]) box:margin=10
            builder()
              if cell.output' > 0
                CellOutput id=(cell.output')
              end
            end
    end
    ScrolledWindow
      For items=(tab.notebook.cells) box:expand=true box:margin=10 builder=(cell)->(Cell(cell))
    HBox margin=10
      Entry text=entry expand=(false, true)
      Button text="Run" onclick=() -> (
        cell = addcell!(nb, entry');
        entry' = "";
        runcell(cell)
      ) margin=(0, 0, 0, 5)
      Button text="Add cell" onclick=() -> (
        addcell!(nb, entry');
        entry' = ""
      ) margin=(0, 0, 0, 5)
    """
end
