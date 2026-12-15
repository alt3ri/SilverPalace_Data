local cw_CharTutorialUI_Tab = {}

function cw_CharTutorialUI_Tab:OnConstruct(PrtCtrl)
  self.PrtCtrl = PrtCtrl
  self.TabID = nil
  self.Widget = nil
end

function cw_CharTutorialUI_Tab:LoadWidget(Widget)
  self:UnLoadWidget()
  if nil == Widget then
    _SP.Logger.LogError("cw_CharTutorialUI_Tab:SetWidget() Widget is nil")
    return
  end
  self.Widget = Widget
  self.EnterButtonBindHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.Widget.Btn_Click.OnClicked, self, self.OnClickedEnter)
end

function cw_CharTutorialUI_Tab:UnLoadWidget()
  if self.EnterButtonBindHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EnterButtonBindHandle)
    self.EnterButtonBindHandle = nil
  end
  self.Widget = nil
  self.TabID = nil
end

function cw_CharTutorialUI_Tab:GetWidget()
  return self.Widget
end

function cw_CharTutorialUI_Tab:SetTabType(TabType)
  self.TabID = TabType
  local Config = self.PrtCtrl.CharTutorialUIDataSystem:GetRepeatableDungeonsTabConfigByID(self.TabID)
  if Config then
    local TabName = Config.TabName
    if TabName then
      self.Widget.Text_NameSel:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabName))
      self.Widget.Text_NameNoSel:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabName))
    end
    local TabDesc = Config.TabDesc
    if TabName then
      self.Widget.Text_DetailNoSel:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabDesc))
      self.Widget.Text_DetailSel:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabDesc))
    end
  else
    _SP.Logger.LogError("cw_CharTutorialUI_Tab:SetTabType() Config is nil, TabType: " .. self.TabID)
  end
end

function cw_CharTutorialUI_Tab:GetTabID()
  return self.TabID
end

function cw_CharTutorialUI_Tab:OnClickedEnter()
  self.PrtCtrl:OnTabClickedEnter(self.TabID, self.TabIndex)
end

return cw_CharTutorialUI_Tab
