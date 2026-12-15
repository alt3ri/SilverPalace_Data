local WPCreatureReader = {}

function WPCreatureReader.GetCreatureConfig(CreatureID, EntryID)
  local SCGrowthID = 0
  local CreatureInfo = {}
  local CreatureInfoA = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterCreatureTable, CreatureID)
  if CreatureInfoA then
    CreatureInfo.Quality = CreatureInfoA.Quality
    CreatureInfo.SCGrowthID = CreatureInfoA.SilverCreatureID
    SCGrowthID = CreatureInfoA.SilverCreatureID
  end
  local CreatureInfoB = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterCreature, CreatureID)
  if CreatureInfoB then
    CreatureInfo.Label = CreatureInfoB.Display
    CreatureInfo.Attribute = CreatureInfoB.AttributeDisplay
    CreatureInfo.HyperLinkTbl = CreatureInfoB.Annotation
    CreatureInfo.SkillDesc = CreatureInfoB.SkillDesc
    CreatureInfo.SkillDescText = _SP.MultiLanguageManager:GetLanguageTransData(CreatureInfo.SkillDesc)
    CreatureInfo.SkillDescValue = CreatureInfoB.SkillDescValue
    if CreatureInfo.SkillDescValue and #CreatureInfo.SkillDescValue > 0 then
      CreatureInfo.SkillDescText = _SP.LocalizeUtil.FormatText(CreatureInfo.SkillDescText, table.unpack(CreatureInfo.SkillDescValue))
    end
  end
  local CreatureInfoC = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_SilverCreatureGrowthTable, SCGrowthID)
  if CreatureInfoC then
    CreatureInfo.Name = CreatureInfoC.Name
  end
  local CreatureInfoD = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable, SCGrowthID)
  if CreatureInfoD then
    CreatureInfo.IconPath_S = CreatureInfoD.IconPath
    CreatureInfo.IconPath_M = CreatureInfoD.IconPathMiddle
    CreatureInfo.IconPath_L = CreatureInfoD.ModelPath
  end
  local CreatureInfoE = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable, SCGrowthID)
  if CreatureInfoE then
    CreatureInfo.SkillName = CreatureInfoE.SkillName
  end
  if nil == EntryID then
    return CreatureInfo
  end
  local CreatureInfoF = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPCreatureLevelTable, CreatureID)
  if CreatureInfoF then
    for _, Info in pairs(CreatureInfoF) do
      if Info.SilverCreatureID == SCGrowthID and Info.WantedPosterEntryID == EntryID then
        CreatureInfo.Level = Info.Level
        break
      end
    end
  end
  return CreatureInfo
end

function WPCreatureReader.GetAttributeList(CreatureID, CreatureUniqID, OutsideAttributeModule, OutsideAttributeDataClass)
  local CreatureInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterCreature, CreatureID)
  local AttributeDisplay = CreatureInfo.AttributeDisplay
  local AttributeUITable = {}
  for _, AttrID in pairs(AttributeDisplay) do
    local display_cfg = OutsideAttributeDataClass.GetOutsideAttributeDisplayConfig(AttrID, true)
    if nil ~= display_cfg then
      local Info = {}
      Info.Name = display_cfg.Name
      if OutsideAttributeModule then
        local Temp = OutsideAttributeModule:GetWantedSilverCreatureAttributeDisplayData(CreatureUniqID, AttrID)
        Info.Value = 0
        if Temp and Temp.Value then
          Info.Value = Temp.Value
        else
          Info.Value = OutsideAttributeDataClass.GetOutsideAttributeValueString(AttrID, 0)
        end
      end
      AttributeUITable[#AttributeUITable + 1] = Info
    end
  end
  return AttributeUITable
end

function WPCreatureReader.GetCreatureColor(Quality)
  local LinearColor = UE.FLinearColor(1, 1, 1, 1)
  local LinearColor_Bg = UE.FLinearColor(1, 1, 1, 1)
  local LinearColor_Slot = UE.FLinearColor(1, 1, 1, 1)
  local LinearColor_Name = UE.FLinearColor(1, 1, 1, 1)
  local CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.White
  if Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.White then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.White
  elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Green then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Green
  elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Blue then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Blue
  elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Purple then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Purple
  elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Gold then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Gold
  end
  local WantedPosterQualityColorConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterQualityColorTable, CurWantedPosterQualityColor)
  if WantedPosterQualityColorConfig then
    if WantedPosterQualityColorConfig.Color then
      LinearColor = _SP.UIUtil.HexToFLinearColor(WantedPosterQualityColorConfig.Color .. "FF")
    end
    if WantedPosterQualityColorConfig.BackgroundColor then
      LinearColor_Bg = _SP.UIUtil.HexToFLinearColor(WantedPosterQualityColorConfig.BackgroundColor .. "FF")
    end
    if WantedPosterQualityColorConfig.SlotColor then
      LinearColor_Slot = _SP.UIUtil.HexToFLinearColor(WantedPosterQualityColorConfig.SlotColor .. "FF")
    end
    if WantedPosterQualityColorConfig.CreatureNameColor then
      LinearColor_Name = _SP.UIUtil.HexToFLinearColor(WantedPosterQualityColorConfig.CreatureNameColor .. "FF")
    end
  end
  return LinearColor, LinearColor_Bg, LinearColor_Slot, LinearColor_Name
end

return WPCreatureReader
