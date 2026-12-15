local c_UMG_Communicate = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Communicate:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CommSpeaker = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommHadeVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CommContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextViewVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.Log("c_UMG_Communicate:OnInitialize")
  self.ParentSubModule.SubSystems.Dialogue.ShowSpeakerHadeIconEvent:Bind(self, self.ShowHadeIcon)
  local Time = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "IntervalTime")
  self.IntervalTime = tonumber(Time)
  self.WidgetBP.SPRichTextBlock_Content.DefaultPlayTime = self.IntervalTime
end

function c_UMG_Communicate:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Communicate:OnUnInitialize")
  self.ParentSubModule.SubSystems.Dialogue.ShowSpeakerHadeIconEvent:UnBind()
end

function c_UMG_Communicate:OnShow()
  _SP.Logger.Log("c_UMG_Communicate:OnShow")
  self.registId1 = self.ParentSubModule.SubSystems.Dialogue.ShowOneLineEvent:Register(self, self.ShowLine)
  self.registId2 = self.ParentSubModule.SubSystems.Dialogue.ShowSpeakerEvent:Register(self, self.ShowSpeaker)
  self.registId3 = self.ParentSubModule.SubSystems.ScenarioUISys.OnHideCurrentLine:Register(self, self.HideCurrentLine)
  self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.Collapsed)
  self.needAnimation = true
end

function c_UMG_Communicate:UnRegisterEvents()
  if self.registId1 then
    self.ParentSubModule.SubSystems.Dialogue.ShowOneLineEvent:UnRegister(self.registId1)
    self.registId1 = nil
  end
  if self.registId2 then
    self.ParentSubModule.SubSystems.Dialogue.ShowSpeakerEvent:UnRegister(self.registId2)
    self.registId2 = nil
  end
  if self.registId3 then
    self.ParentSubModule.SubSystems.ScenarioUISys.OnHideCurrentLine:UnRegister(self.registId3)
    self.registId3 = nil
  end
end

function c_UMG_Communicate:OnHidden()
  _SP.Logger.Log("c_UMG_Communicate:OnHidden")
  self:UnRegisterEvents()
end

function c_UMG_Communicate:ShowLine(text)
  _SP.Logger.Log("c_UMG_Communicate:ShowLine:" .. tostring(text))
  self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingScenarioLocalized("CommContent", tonumber(text))
  if self.needAnimation then
    self:PlayAnimation("_In")
    self.needAnimation = false
  end
end

function c_UMG_Communicate:ShowSpeaker(speakerID)
  _SP.Logger.Log("c_UMG_Communicate:ShowSpeaker:" .. tostring(speakerID))
  local speakerId = tonumber(speakerID)
  if 0 == speakerId then
    local playerInfo = _SP.NetWork:GetPlayerInfo()
    local playName = "Player"
    if playerInfo then
      playName = playerInfo.role_name
    end
    self:SetWidgetLuaBindingValue("CommSpeaker", playName)
  else
    local speakerRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ScenarioSpeakerNameConfig, speakerId)
    if speakerRow then
      local speakerName = self.ParentSubModule.SubSystems.ScenarioUISys:GetGeneralTransFormatText(speakerRow.TextID) or ""
      self:SetWidgetLuaBindingValue("CommSpeaker", speakerName)
    else
      self:SetWidgetLuaBindingValue("CommSpeaker", "")
      _SP.Logger.LogWarn("speakerId:" .. speakerID .. " not in the table ScenarioSpeakerNameConfig")
    end
  end
end

function c_UMG_Communicate:ShowHadeIcon(iconId)
  _SP.Logger.Log("c_UMG_Communicate:ShowHadeIcon:" .. tostring(iconId))
  local IconId = iconId or 0
  local IconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ScenarioHardIconConfig, tonumber(IconId))
  if nil ~= IconConfig then
    _SP.LoadManager:AsyncLoadAsset(IconConfig.Value, self, self.OnLoadIcon, {
      self.WidgetBP,
      "Image_Head"
    }, "Scenario")
  else
    self:SetWidgetLuaBindingValue("CommHadeVisibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Communicate:OnLoadIcon(DelegateID, IconObject, ImgWidget, ImgWidgetIconName, ErrorCode)
  _SP.Logger.Log("c_UMG_Communicate:OnLoadIcon:" .. tostring(ImgWidgetIconName))
  _SP.LoadManager:ReleaseLoadHandle(DelegateID)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_Communicate:OnLoadIcon load failed, ImgWidgetIconName=%s, ErrorCode=%s", tostring(ImgWidgetIconName), tostring(ErrorCode))
    return
  end
  if nil == IconObject or nil == ImgWidget then
    _SP.Logger.LogError("c_UMG_Communicate:OnLoadIcon IconObject or ImgWidget is nil, ImgWidgetIconName=%s", tostring(ImgWidgetIconName))
    return
  end
  local ShowImage = ImgWidget[ImgWidgetIconName]
  if nil == ShowImage then
    _SP.Logger.LogError("c_UMG_Communicate:OnLoadIcon ShowImage is nil, ImgWidgetIconName=%s", tostring(ImgWidgetIconName))
    return
  end
  local DMI = ShowImage:GetDynamicMaterial()
  if nil == DMI then
    _SP.Logger.LogError("c_UMG_Communicate:OnLoadIcon DMI is nil, ImgWidgetIconName=%s", tostring(ImgWidgetIconName))
    return
  end
  DMI:SetTextureParameterValue("BaseTexture", IconObject)
  self:SetWidgetLuaBindingValue("CommHadeVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Communicate:HideCurrentLine()
  _SP.Logger.Log("c_UMG_Communicate:HideCurrentLine")
  self:PlayAnimation("_Out")
  self.needAnimation = true
end

function c_UMG_Communicate:_Out_OnAnimationEnd()
  _SP.Logger.Log("c_UMG_Communicate:_Out_OnAnimationEnd")
  if self.ParentSubModule.SubSystems.ScenarioUISys:UIStyleIsVaild(_SP.DataManager.DataEnumTypeConfig.ScenarioType.F, 5) then
    self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.Collapsed)
  end
  if self.needClose then
    self.ViewModel:CloseWidget(self.WidgetName)
    self.needClose = false
  end
end

function c_UMG_Communicate:CloseWithAnim()
  _SP.Logger.Log("c_UMG_Communicate:CloseWithAnim")
  self:UnRegisterEvents()
  self.needClose = true
  self:PlayAnimation("_Out")
  self.needAnimation = true
end

return c_UMG_Communicate
