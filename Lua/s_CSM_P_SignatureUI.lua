local s_CSM_P_SignatureUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_SignatureUI:OnConstruct(waitingList)
end

function s_CSM_P_SignatureUI:OnInitialize(waitingList)
  self._signature_changed_bind_id = self:GetSocialization():RegisterPlayerIntroductionChangedDelegate(self, self.OnSignatureChanged)
end

function s_CSM_P_SignatureUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_P_SignatureUI:OnActive()
end

function s_CSM_P_SignatureUI:OnClear(waitingList)
end

function s_CSM_P_SignatureUI:OnUnInitialize()
  if self._signature_changed_bind_id ~= nil then
    self:GetSocialization():UnRegisterPlayerIntroductionChangedDelegate(self._signature_changed_bind_id)
    self._signature_changed_bind_id = nil
  end
end

function s_CSM_P_SignatureUI:OnConfirmSignature(name, unlockToast)
  self._unlock_toast = unlockToast
  return self:GetSocialization():Request_ChangeIntroduction(name)
end

function s_CSM_P_SignatureUI:OnSignatureChanged(result, new_signature, old_signature)
  if self._unlock_toast == true then
    local PopupSystem = self:GetPopupSystem()
    if PopupSystem then
      local successToastID = self:localizationTextIDByKey("SignatureSuccessToast")
      PopupSystem:ShowToastWidgetByID(successToastID)
    end
  end
end

function s_CSM_P_SignatureUI:InitData()
  self._unlock_toast = false
end

function s_CSM_P_SignatureUI:LocalCheckName(name)
  local Socialization = self:GetSocialization()
  if nil == Socialization then
    return false, nil
  end
  local is_valid = self.ParentSubModule.SensitiveWord:CheckValidWord(name, true)
  if not is_valid then
    return false, self:localizationTextIDByKey("Unrecognizable")
  end
  return true
end

function s_CSM_P_SignatureUI:CheckSensitiveBlock(name)
  name = name or ""
  local signature_length_limit = self:GetSignatureLengthLimit()
  if type(signature_length_limit) == "number" and signature_length_limit < self:GetSignatureLength(name) then
    return false, self:localizationTextIDByKey("SignatureTooLong")
  end
  return true, nil
end

function s_CSM_P_SignatureUI:GetSignatureLength(name)
  local sensitive_word = self.ParentSubModule.SensitiveWord
  return nil ~= sensitive_word and sensitive_word:GetTextLength(name) or 0
end

function s_CSM_P_SignatureUI:GetSignatureLengthLimit()
  local Socialization = self:GetSocialization()
  return nil ~= Socialization and Socialization:GetIntroductionLengthLimit()
end

function s_CSM_P_SignatureUI:GetSignatureNumberLengthLimit()
  local Socialization = self:GetSocialization()
  return nil ~= Socialization and Socialization:GetIntroductionNumberLengthLimit()
end

function s_CSM_P_SignatureUI:GetPopupSystem()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Profile_PersonalSignature_Popup: \232\142\183\229\143\150 Popup \229\173\144\230\168\161\229\157\151\229\164\177\232\180\165")
    return nil
  end
  return Popup:GetSubModuleSystem("PopupSystem")
end

function s_CSM_P_SignatureUI:GetSocialization()
  return self.ParentSubModule.Socialization
end

function s_CSM_P_SignatureUI:localizationTextIDByKey(key)
  local SignatureTips = self.ParentSubModule.SubModuleConfig.SignatureLocalizationText
  return SignatureTips and SignatureTips[key] or nil
end

function s_CSM_P_SignatureUI:localizationTextByKey(key)
  local trans_index = self:localizationTextIDByKey(key)
  return nil ~= trans_index and _SP.MultiLanguageManager:GetLanguageTransData(trans_index) or nil
end

return s_CSM_P_SignatureUI
