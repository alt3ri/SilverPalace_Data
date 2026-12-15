local c_UMG_HuntFlowUI_KillBossAvatar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HuntFlowUI_KillBossAvatar:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    BossAvatar_Overlay_Killed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BattleResults_ClaimPrompt_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BossAvatar_CP_Killed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BossAvatar_Text_KilledName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BossAvatar_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BossAvatar_Overlay_KilledName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.HuntSettlementUISys = self:GetSubModuleSystem("HuntSettlementUI")
  self.CommonInEndDelegateID = self:RegisterCommonInAnimationEndDelegate(self, self.OnCommonInAnimationEnd)
end

function c_UMG_HuntFlowUI_KillBossAvatar:OnCommonInAnimationEnd()
  _SP.Logger.Log("[c_UMG_HuntFlowUI_KillBossAvatar] BindAnimEvent Common_In_OnAnimationEnd")
  local args = {
    WidgetBP = self.WidgetBP.BossAvatar,
    AnimationName = "KillAnim",
    LuaObject = self,
    Callback = self.OnPlayKillAnimEnd,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self:PlayUserWidgetAnimation(args)
  self:SetWidgetLuaBindingValue("BossAvatar_Overlay_Killed_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("BossAvatar_CP_Killed_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_HuntFlowUI_KillBossAvatar:OnUnInitialize()
  self:ClearData()
end

function c_UMG_HuntFlowUI_KillBossAvatar:OnShow()
  self:InitData()
  self:SetWidgetLuaBindingValue("BossAvatar_Overlay_Killed_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("BossAvatar_CP_Killed_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("BossAvatar_Overlay_KilledName_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_HuntFlowUI_KillBossAvatar:ClearData()
  if self._BossAvatarIconLoadHandle then
    _SP.LoadManager:ReleaseLoadHandle(self._BossAvatarIconLoadHandle)
    self._BossAvatarIconLoadHandle = nil
  end
  if self.CommonInEndDelegateID then
    self:UnRegisterCommonInAnimationEndDelegate(self.CommonInEndDelegateID)
    self.CommonInEndDelegateID = nil
  end
end

function c_UMG_HuntFlowUI_KillBossAvatar:OnHidden()
  self:ClearData()
end

function c_UMG_HuntFlowUI_KillBossAvatar:InitData()
  local HuntSettlementInfo = self.HuntSettlementUISys:GetHuntSettlementInfo()
  if not HuntSettlementInfo then
    return
  end
  self:SetWidgetLuaBindingLocalizedText("BattleResults_ClaimPrompt_SPTxt_TitleItem_Text", 1831100027)
  local HuntUITable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, HuntSettlementInfo.HuntID)
  if not HuntUITable then
    return
  end
  self._BossAvatarIconLoadHandle = _SP.LoadManager:AsyncLoadAsset(HuntUITable.HuntIconPath, self, self.OnBossAvatarIconsLoadFinished)
  self:InitBossInfo(HuntSettlementInfo.HuntID, HuntSettlementInfo.BossNodeID)
end

function c_UMG_HuntFlowUI_KillBossAvatar:InitBossInfo(HuntID, BossNodeID)
  local HuntUITable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, HuntID)
  if not HuntUITable then
    return
  end
  local HuntNodeUITable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, BossNodeID)
  if not HuntNodeUITable then
    return
  end
  local NameText = self:GetLocalizedText(HuntNodeUITable and HuntNodeUITable.CardNameID or HuntNodeUITable.NameID or 0)
  self.WidgetBP.BossAvatar.Text_KilledName:SetText(NameText)
  self.WidgetBP.BossAvatar.Text_Name:SetText(NameText)
end

function c_UMG_HuntFlowUI_KillBossAvatar:GetLocalizedText(TextID)
  if nil == TextID or 0 == TextID or "" == TextID then
    return ""
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(TextID) or ""
end

function c_UMG_HuntFlowUI_KillBossAvatar:OnBossAvatarIconsLoadFinished(Handle, Texture)
  self:SetBossAvatarTexture(self.WidgetBP.BossAvatar.Icon_Avatar, "BaseColorTexture", Texture)
  self:SetBossAvatarTexture(self.WidgetBP.BossAvatar.Icon_AvatarBg, "BaseColorTexture", Texture)
  self:SetBossAvatarTexture(self.WidgetBP.BossAvatar.Icon_FocusBg, "MaskTexture", Texture)
end

function c_UMG_HuntFlowUI_KillBossAvatar:SetBossAvatarTexture(WidgetBP, Parameter, Texture)
  if WidgetBP then
    local ImageMaterial = WidgetBP:GetDynamicMaterial()
    if ImageMaterial and Texture then
      ImageMaterial:SetTextureParameterValue(Parameter, Texture)
    end
  end
end

function c_UMG_HuntFlowUI_KillBossAvatar:OnPlayKillAnimEnd()
  _SP.Logger.Log("c_UMG_HuntFlowUI_KillBossAvatar:OnPlayKillAnimEnd")
  self.HuntSettlementUISys:ShowBossReward()
end

return c_UMG_HuntFlowUI_KillBossAvatar
