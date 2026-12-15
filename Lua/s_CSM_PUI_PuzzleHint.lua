local s_CSM_PUI_PuzzleHint = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PUI_PuzzleHint:OnConstruct(waitingList)
end

function s_CSM_PUI_PuzzleHint:OnInitialize(waitingList)
  self.CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  self.bIsShowHint = false
  self.PuzzleModule = self:GetOtherSubModule("PuzzleModule")
  if self.PuzzleModule then
    self.OnTipShowHandle = self.PuzzleModule:RegisterRefreshTipUIEvent(self, self.OnTipShow)
  end
end

function s_CSM_PUI_PuzzleHint:OnUnInitialize()
  if self.PuzzleModule then
    self.PuzzleModule:UnregisterRefreshTipUIEvent(self.OnTipShowHandle)
  end
end

function s_CSM_PUI_PuzzleHint:OnActive()
end

function s_CSM_PUI_PuzzleHint:OnClear(waitingList)
end

function s_CSM_PUI_PuzzleHint:OnTipShow(bIsShow, DescID)
  if bIsShow == self.bIsShowHint then
    return
  else
    self.bIsShowHint = bIsShow
  end
  _SP.Logger.Log("s_CSM_PUI_PuzzleHint:OnTipShow", bIsShow)
  if bIsShow then
    self.DescID = DescID
    if self.ControllerID then
      local Controller = self.ViewModel:GetWidgetLuaObjectByID(self.ControllerID)
      if Controller then
        if not self.HUDHandle and self.CommonUISubModule then
          local WidgetBP = self.ViewModel:GetWidgetBlueprintObjectByID(self.ControllerID)
          if WidgetBP then
            self.HUDHandle = self.CommonUISubModule:AddWidgetToHUD(WidgetBP, "HUD_Nav", UE.EHorizontalAlignment.HAlign_Fill, UE.EVerticalAlignment.VAlign_Fill)
          end
        end
        Controller:Open(self.DescID)
        return
      end
    end
    self.ParentSubModule:RequestDynamicWidgetController("UMG_PuzzleUI_Hint", self, self.OnWidgetLoadedFinish)
  else
    local Controller = self.ViewModel:GetWidgetLuaObjectByID(self.ControllerID)
    if Controller then
      Controller:Close()
    end
  end
end

function s_CSM_PUI_PuzzleHint:OnWidgetLoadedFinish(ControllerID)
  self.ControllerID = ControllerID
  if not self.bIsShowHint then
    return
  end
  local Controller = self.ViewModel:GetWidgetLuaObjectByID(self.ControllerID)
  if Controller then
    if self.CommonUISubModule then
      local WidgetBP = self.ViewModel:GetWidgetBlueprintObjectByID(self.ControllerID)
      if WidgetBP then
        self.HUDHandle = self.CommonUISubModule:AddWidgetToHUD(WidgetBP, "HUD_Nav", UE.EHorizontalAlignment.HAlign_Fill, UE.EVerticalAlignment.VAlign_Fill)
      end
    end
    Controller:Open(self.DescID)
  end
end

function s_CSM_PUI_PuzzleHint:TryRemoveFromHUD()
  if self.HUDHandle then
    self.CommonUISubModule:RemoveWidgetFromHUDByHandle(self.HUDHandle)
    self.HUDHandle = nil
  end
end

return s_CSM_PUI_PuzzleHint
