const WELCOME_TEXT = """
Welcome to <b>Nb.jl</b>.
Nb.jl is a very simple reactive notebook built with
<a href="https://github.com/ken-morel/Gtak.jl">Gtak.jl</a>.
You can run julia commands and visualize the results with
minimal multimedia support.
"""
function EditorContent(onmount, editor)
    ctx = Ref{Union{PageContext,Nothing}}(nothing)
    onmount() do _, context
        ctx[] = context
        () -> begin
            ctx[] = nothing
        end
    end

    @ionic function addtab(tab)
        editor.ctab' = tab
        alter!(editor.tabs) do tabs
            push!(tabs, tab)
        end
    end
    @ionic function createnew()
        addtab(EditorTab())
    end
    @ionic function opennew()
        gmain() do
            open_dialog("Select a notebook") do file
                (isnothing(file) || isempty(file)) && return
                nb = notebook()
                try
                    read!(nb, file)
                catch e
                    info_dialog("Error opening file $(e)")
                    return
                end
                addtab(EditorTab(notebook = nb, path = Reactant(file)))
            end
        end
    end
    @ionic function savecurrent()
        tab = editor.ctab'
        if isnothing(tab.path')
            return savenew()
        end
        write(tab.path', tab.notebook)
    end
    @ionic function savenew()
        tab = editor.ctab'
        gmain() do
            save_dialog("Open a notebook") do path
                (isnothing(path) || isempty(path)) && return
                tab.path' = path
                savecurrent()
            end
        end
    end
    return efus"""
    Menu()
      HBox
        Button text="open" onclick=opennew
        Button text="new" onclick=createnew
        Button text="Save" onclick=savecurrent
        Button text="Save as" onclick=savenew
    end
    HomeTab()
      VBox margin=50 align=A_C
        BoxFrame box:margin=50 box:align=A_C
          Label text=WELCOME_TEXT margin=20
          HBox expand=true
            Button text="Create" onclick=createnew
            Box expand=true
            Button text="Open" onclick=opennew
    end

    Menu
    Separator
    Switched value=(isempty(editor.tabs'))::Bool
      builder(notabs)
        if notabs
          Box lay:tablabel="Home" expand=true
            HomeTab
        else
          GtakNotebook tabs=(editor.tabs)
            builder(tab)
              NotebookTab label=(something(tab.path', "New notebook*"))::String
                Box expand=true
                  Tab tab=tab
            end
        end
      end
    """
end

return EditorPage(e::Editor) = ReloadablePage(o -> EditorContent(o, e))
