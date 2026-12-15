local DebugDrawUtil = {}
DebugDrawUtil.EnableShowTopLeftText = nil

function DebugDrawUtil.GetEnableShowTopLeftText()
  if DebugDrawUtil.EnableShowTopLeftText == nil then
    DebugDrawUtil.EnableShowTopLeftText = _SP.CPPUtil.GetIniInfo("GMDebug.ini", "DebugPanel", "EnableTopLeftText") == "True"
  end
  return DebugDrawUtil.EnableShowTopLeftText
end

function DebugDrawUtil.DrawBox(Center, Extent, Color, Rotator, LifeTime, Thickness)
end

function DebugDrawUtil.DrawString(Center, Text, Color, LifeTime, bIgnoreTopLeftText)
end

function DebugDrawUtil.DrawSphere(Center, Radius, Segments, Color, LifeTime, bIgnoreTopLeftText, Thickness)
end

function DebugDrawUtil.DrawPoint(Center, Size, Color, LifeTime, bIgnoreTopLeftText)
end

function DebugDrawUtil.DrawArrow(Start, End_, ArrowSize, Color, LifeTime, Thickness)
end

function DebugDrawUtil.DrawTextToHUD(Key, TimeToDisplay, DisplayColor, DebugMessage)
end

return DebugDrawUtil
