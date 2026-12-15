local s_BW_BM_BigMapUtils = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_BM_BigMapUtils:OnConstruct(waitingList)
end

function s_BW_BM_BigMapUtils:OnInitialize(waitingList)
end

function s_BW_BM_BigMapUtils:OnUnInitialize()
end

function s_BW_BM_BigMapUtils:SetTrackButtonText(Controller, NavType, PointID)
  local NavModule = Controller:GetOtherSubModule("NavigationSubModule")
  if not NavModule then
    return
  end
  local NavPointInfo = NavModule:GetNavPointInfo(NavType, PointID)
  if NavPointInfo then
    Controller:SetWidgetLuaBindingLocalizedText("Btn_Right_Text_Info_Text", 1010500016)
  else
    Controller:SetWidgetLuaBindingLocalizedText("Btn_Right_Text_Info_Text", 1010500015)
  end
end

return s_BW_BM_BigMapUtils
