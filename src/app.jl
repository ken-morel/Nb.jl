export createapplication

function createapplication()
    return application("cm.gtak.test") do app
        window(EditorPage(Editor()), app)
    end
end
