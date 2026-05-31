-- load the ui

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/AzeemFor/xono-library/refs/heads/main/source.lua"))()

-- create a window

local MainUI = Library:CreateWindow("Example script", "idk", Enum.KeyCode.K)

-- create a tab

local Tab1 = Library:CreateTab(MainUI, "tab name")

-- make a toggle

Tab1:CreateToggle("title of toggle", function(state)
    print("Toggle State: ", state) -- what the toggle should do when toggled
end)

-- create a button

Tab1:CreateButton("title of button", function()
    print("Button clicked!") -- what the button should do when clicked
end)

- create a slider

Tab1:CreateSlider("title of slider", 0, 100, function(val) -- 0, 100 is the limit of the slider
    print("Slider value: ", val) -- what the slider should increase/decrease
end)
