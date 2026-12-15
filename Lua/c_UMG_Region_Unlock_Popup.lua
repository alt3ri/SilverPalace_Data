local c_UMG_Region_Unlock_Popup = _SP.MakeClass("Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_MiddlePopup_UIBase")

function c_UMG_Region_Unlock_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Unlock_Txt_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Unlock_Txt_Region = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_Region_Unlock_Popup:OnUnInitialize()
end

function c_UMG_Region_Unlock_Popup:InitData(showData)
  _SP.Logger.Log("  c_UMG_Region_Unlock_Popup:InitData ")
  local TitleID, DescID = tonumber(showData[1]), tonumber(showData[2])
  local CaseUnlock = tonumber(showData[3] or 0)
  if CaseUnlock and CaseUnlock > 0 then
    self:ShowCaseUnlockDesc(TitleID)
  else
    self:ShowRegionUnlockDesc(TitleID, DescID)
  end
end

function c_UMG_Region_Unlock_Popup:ShowRegionUnlockDesc(TitleID, DescID)
  if not DescID then
    local SubRegionId = TitleID
    local P_SubRegionTable_Info = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, SubRegionId)
    if not P_SubRegionTable_Info then
      _SP.Logger.LogCfgError("C_SubRegionData", SubRegionId, nil, "c_UMG_Region_Unlock_Popup:InitData  Get  Table:P_SubRegionTable  SubRegionId:%d  Failed", SubRegionId)
      return
    end
    self:SetWidgetLuaBindingLocalizedText("Unlock_Txt_Title", 1820100011)
    self:SetWidgetLuaBindingLocalizedText("Unlock_Txt_Region", P_SubRegionTable_Info.NameID)
  else
    if TitleID then
      self:SetWidgetLuaBindingLocalizedText("Unlock_Txt_Title", TitleID)
    else
      self:SetWidgetLuaBindingLocalizedText("Unlock_Txt_Title", 1019900105)
    end
    self:SetWidgetLuaBindingLocalizedText("Unlock_Txt_Region", DescID)
  end
end

function c_UMG_Region_Unlock_Popup:ShowCaseUnlockDesc(TitleID)
  local SubRegionId = TitleID
  local C_CaseUITable_Info = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, SubRegionId)
  if not C_CaseUITable_Info then
    _SP.Logger.LogCfgError("C_CaseUITable", SubRegionId, nil, "c_UMG_Region_Unlock_Popup:InitData  Get  Table:C_CaseUITable  SubRegionId:%d  Failed", SubRegionId)
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Unlock_Txt_Title", 1755100061)
  self:SetWidgetLuaBindingLocalizedText("Unlock_Txt_Region", C_CaseUITable_Info.NameID)
end

function c_UMG_Region_Unlock_Popup:OnShow()
  _SP.Logger.Log("  c_UMG_Region_Unlock_Popup:OnShow")
  self:StopAllUserWidgetAnimationEvent()
  self:PlayAnimation_ReceiveEndByTimer("Anim_In")
  self.CurrentAnimationName = "Anim_In"
  self.AnimationPlaying = true
end

function c_UMG_Region_Unlock_Popup:Anim_In_OnAnimationEnd()
  _SP.Logger.Log("  c_UMG_Region_Unlock_Popup:Anim_In_OnAnimationEnd")
  self:PlayAnimation_ReceiveEndByTimer("Anim_Out")
  self.CurrentAnimationName = "Anim_Out"
end

function c_UMG_Region_Unlock_Popup:Anim_Out_OnAnimationEnd()
  _SP.Logger.Log("  c_UMG_Region_Unlock_Popup:Anim_Out_OnAnimationEnd")
  self.ParentSubModule:RemoveCurPopUp()
  self.AnimationPlaying = false
  self.CurrentAnimationName = false
end

function c_UMG_Region_Unlock_Popup:OnHidden()
  _SP.Logger.Log("  c_UMG_Region_Unlock_Popup:OnHidden")
end

return c_UMG_Region_Unlock_Popup
