-- Load UI Library
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/AzeemFor/xono-library/refs/heads/main/source.lua"))()

-- Create main frame
local MainUI = Library:CreateWindow("Example script", Enum.KeyCode.K)

-- Create tab
local Tab1 = Library:CreateTab(MainUI, "tab name")

-- Toggle element
Tab1:CreateToggle("title of toggle", function(state)
    print("Toggle State: ", state) -- Toggle action here
end)

-- Button element
Tab1:CreateButton("title of button", function()
    print("Button clicked!") -- Button action here
end)

-- Slider element (min, max)
Tab1:CreateSlider("title of slider", 0, 100, function(val)
    print("Slider value: ", val) -- Slider action here
end)

-- Text label / paragraph
Tab1:CreateParagraph("paragraph title", "hi guys this is a paragraph/label for the ui")
