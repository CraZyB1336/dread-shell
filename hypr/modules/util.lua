function Double_Press(key, action, ms)
  local presses = 0
  hl.bind(key, function()
    presses = presses + 1
    if presses == 1 then
      hl.timer(function()
        if presses == 2 then
          hl.dispatch(action)
        end
        presses = 0
      end, { timeout = ms or 300, type = "oneshot" })
    end
  end)
end
