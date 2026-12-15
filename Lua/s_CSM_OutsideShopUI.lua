local s_CSM_OutsideShopUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_OutsideShopUI:OnConstruct(waitingList)
end

function s_CSM_OutsideShopUI:OnInitialize(waitingList)
  self.ShopSys = _SP.ModuleManager.CurrentModule.SubModules.ShopModule.SubSystems.MainShopSystem
end

function s_CSM_OutsideShopUI:OnActive()
end

function s_CSM_OutsideShopUI:OnClear(waitingList)
end

function s_CSM_OutsideShopUI:OnUnInitialize()
end

function s_CSM_OutsideShopUI:OnCoreTick(DeltaTime)
end

function s_CSM_OutsideShopUI:FormatBuffDescription(desc_id, desc_params)
  desc_id = tonumber(desc_id)
  if nil == desc_id then
    return ""
  end
  local desc = _SP.MultiLanguageManager:GetLanguageTransData(desc_id)
  if type(desc_params) == "string" and "" ~= desc_params then
    desc_params = _SP.SPUtil.split(desc_params, "#", true)
  end
  if type(desc_params) == "table" and #desc_params > 0 then
    return _SP.LocalizeUtil.FormatText(desc, table.unpack(desc_params))
  end
  return desc or ""
end

function s_CSM_OutsideShopUI:GetBuffIconPathByOutsideBuffId(OutsideBuffId)
  local IconPath
  local OutsideBuffInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_OutsideBuffTable, OutsideBuffId)
  if OutsideBuffInfo then
    local BuffEffectInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuffUITable, OutsideBuffInfo.BuffEffectID)
    if BuffEffectInfo then
      IconPath = BuffEffectInfo.IconPath
    else
      _SP.Logger.LogCfgError("C_BuffUITable", OutsideBuffInfo.BuffEffectID, nil, "s_CSM_OutsideShopUI:GetBuffIconPathByOutsideBuffId Get C_BuffUITable  Data Failed OutsideBuffId:%s", tostring(OutsideBuffId))
    end
  else
    _SP.Logger.LogCfgError("C_OutsideBuffTable", OutsideBuffId, nil, "s_CSM_OutsideShopUI:GetBuffIconPathByOutsideBuffId Get C_OutsideBuffTable Data Failed OutsideBuffId:%s", tostring(OutsideBuffId))
  end
  return IconPath
end

function s_CSM_OutsideShopUI:OnLoadIcon(DelegateID, IconObject, ImgWidget, ImgWidgetIconName)
  if ImgWidget then
    ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(IconObject)
  end
end

return s_CSM_OutsideShopUI
