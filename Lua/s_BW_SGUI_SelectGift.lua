local s_BW_SGUI_SelectGift = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_SGUI_SelectGift:OnConstruct(waitingList)
end

function s_BW_SGUI_SelectGift:OnInitializeNetworkData(waitingList)
end

function s_BW_SGUI_SelectGift:OnActive()
end

function s_BW_SGUI_SelectGift:OnClear(waitingList)
end

function s_BW_SGUI_SelectGift:OnInitialize()
  self.SystemControllerHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.SelectGiftUI)
  if self.SystemControllerHandle ~= nil then
    self.SystemControllerHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.SystemControllerHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
end

function s_BW_SGUI_SelectGift:OnUnInitialize()
  if self.SystemControllerHandle ~= nil then
    self.SystemControllerHandle:UnRegisterOnSystemFunctionActive()
    self.SystemControllerHandle:UnRegisterOnSystemFunctionDeActive()
  end
end

function s_BW_SGUI_SelectGift:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  if Params.ActiveParams.CommonItem then
    self:OpenSelectCommonItemWidget(Params)
  elseif Params.ActiveParams.CharacterCard then
    self:OpenSelectCharacterWidget(Params)
  elseif Params.ActiveParams.Motive then
    self:OpenSelectMotiveWidget(Params)
  end
end

function s_BW_SGUI_SelectGift:OnSystemFunctionDeActive(Params)
  if self.SelectWidget then
    self.ViewModel:CloseWidget(self.SelectWidget.WidgetName)
  end
end

function s_BW_SGUI_SelectGift:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_BW_SGUI_SelectGift:OpenSelectCommonItemWidget(Params)
  self.SelectWidget = self.ViewModel:GetWidgetLuaObject("UMG_SelectGift_Popup")
  if self.SelectWidget then
    self.SelectWidget:SetGiftItemParam(Params.ActiveParams.CommonItem)
    self.ViewModel:OpenWidget(self.SelectWidget.WidgetName)
  end
end

function s_BW_SGUI_SelectGift:OpenSelectMotiveWidget(Params)
  self.SelectWidget = self.ViewModel:GetWidgetLuaObject("UMG_SelectGift_Popup_Main")
  if self.SelectWidget then
    self.SelectWidget:SetGiftItemParam(Params.ActiveParams.Motive)
    self.ViewModel:OpenWidget(self.SelectWidget.WidgetName)
  end
end

function s_BW_SGUI_SelectGift:OpenSelectCharacterWidget(Params)
  self.SelectWidget = self.ViewModel:GetWidgetLuaObject("UMG_SelectGift_Popup_Main")
  if self.SelectWidget then
    self.SelectWidget:SetGiftItemParam(Params.ActiveParams.CharacterCard)
    self.ViewModel:OpenWidget(self.SelectWidget.WidgetName)
  end
end

return s_BW_SGUI_SelectGift
