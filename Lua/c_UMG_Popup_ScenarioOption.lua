local c_UMG_Popup_ScenarioOption = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_ScenarioOption:OnInitialize()
  self.lines = {}
end

function c_UMG_Popup_ScenarioOption:OnUnInitialize()
  self.lines = {}
  if self.OnPickOption then
    self.OnPickOption = nil
  end
end

function c_UMG_Popup_ScenarioOption:OnShow()
  self:OnRefreshMenuList()
end

function c_UMG_Popup_ScenarioOption:OnHidden()
end

function c_UMG_Popup_ScenarioOption:ShowOptions(lines, luaobject, callback, ...)
  local len = #lines
  self.lines = lines
  self.OnPickOption = _SP.DeclarationUtil.LuaDelegate()
  self.OnPickOption:Bind(luaobject, callback, ...)
  self.WidgetBP.FallView:SetShowItemCount(len)
  local buttonList = self.WidgetBP.FallView:GetAllContainerItem():ToTable()
  for i = 1, len do
    local buttonItem = buttonList[i]
    if buttonItem then
      _SP.DelegateEntry:RegisterMulticastCPPDelegate(buttonItem.Status_Button.OnClicked, self, function()
        self:OnClickedButtonItem(i + self.WidgetBP.FallView.CurrentTopIndex)
      end)
    end
  end
end

function c_UMG_Popup_ScenarioOption:OnRefreshMenuList()
  local buttonList = self.WidgetBP.FallView:GetAllContainerItem():ToTable()
  local len = #self.lines
  if 0 == len then
    return
  end
  for i = 1, len do
    local buttonItem = buttonList[i]
    if buttonItem then
      buttonItem:StopAnimation(buttonItem.Out_Option)
      buttonItem.TextBlock_69:SetText(self.lines[i].text)
      buttonItem:PlayAnimation(buttonItem.In_Option)
    end
  end
end

function c_UMG_Popup_ScenarioOption:OnClickedButtonItem(index)
  if self.OnPickOption then
    self.OnPickOption:ExecuteIfBind(index)
    self.OnPickOption = nil
  end
  local buttonList = self.WidgetBP.FallView:GetAllContainerItem():ToTable()
  local len = #self.lines
  if len > 0 then
    for i = 1, len do
      local buttonItem = buttonList[i]
      if buttonItem then
        buttonItem:PlayAnimation(buttonItem.Out_Option)
      end
    end
  end
  self.lines = {}
  self.ParentSubModule.SubSystems.PopupSystem.ScenarioOptionIsClose = true
end

return c_UMG_Popup_ScenarioOption
