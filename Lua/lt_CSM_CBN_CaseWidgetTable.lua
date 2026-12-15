local M = {}
local T = _SP.DataManager.DBConfig.TableType
local CASE_COLUMN_BY_TYPE = {
  [1] = "Main",
  [2] = "Side",
  [3] = "Deduction",
  [4] = "Region"
}
local mappingRowsByUmgType, styleRowByCaseTypeCache, overrideRowByCaseId

local function normalizeUmgType(mug)
  if nil == mug then
    return nil
  end
  return type(mug) == "string" and tonumber(mug) or mug
end

local function buildMappingIndex()
  mappingRowsByUmgType = {}
  local tbl = _SP.DataManager:GetTable(T.C_CaseWidgetUITable)
  if not tbl then
    return
  end
  for _, mrow in pairs(tbl) do
    local mt = normalizeUmgType(mrow.BoardUMGType)
    if nil ~= mt then
      local list = mappingRowsByUmgType[mt]
      if not list then
        list = {}
        mappingRowsByUmgType[mt] = list
      end
      list[#list + 1] = mrow
    end
  end
end

function M.GetMappingRowsForBoardUmgType(boardUmgType)
  if nil == mappingRowsByUmgType then
    buildMappingIndex()
  end
  return mappingRowsByUmgType[boardUmgType] or {}
end

local function buildStyleRowIndex()
  styleRowByCaseTypeCache = {}
  local tbl = _SP.DataManager:GetTable(T.C_CaseWidgetUITable)
  if not tbl then
    return
  end
  local byColumn = {}
  for colName, _ in pairs(CASE_COLUMN_BY_TYPE) do
    byColumn[CASE_COLUMN_BY_TYPE[colName]] = {}
  end
  for _, mrow in pairs(tbl) do
    local field = mrow.CaseWidgetTableName
    if type(field) == "string" and "" ~= field then
      for colName, colValues in pairs(byColumn) do
        local v = mrow[colName]
        if nil ~= v then
          colValues[field] = v
        end
      end
    end
  end
  for colName, merged in pairs(byColumn) do
    if nil ~= next(merged) then
      styleRowByCaseTypeCache[colName] = merged
    end
  end
end

function M.FindWidgetUITableRowByCaseType(caseType)
  local colName = CASE_COLUMN_BY_TYPE[caseType]
  if not colName then
    return nil
  end
  if nil == styleRowByCaseTypeCache then
    buildStyleRowIndex()
  end
  return styleRowByCaseTypeCache[colName]
end

function M.GetStyleField(styleRow, fieldName)
  if not (styleRow and fieldName) or "" == fieldName then
    return nil
  end
  return styleRow[fieldName]
end

function M.GetStyleRowWithMainCaseOverrides(caseID, caseSys)
  if not caseSys then
    return nil
  end
  local caseType = caseSys:GetCaseType(caseID)
  local styleRow = M.FindWidgetUITableRowByCaseType(caseType)
  if not styleRow then
    return nil
  end
  local CaseTypeEnum = _SP.DataManager.DataEnumTypeConfig.CaseType
  if caseType ~= CaseTypeEnum.Main then
    return styleRow
  end
  if nil ~= overrideRowByCaseId then
    local cached = overrideRowByCaseId[caseID]
    if nil ~= cached then
      return cached
    end
  end
  local caseRow = _SP.DataManager:GetTableRowByID(T.C_CaseUITable, caseID)
  if not caseRow then
    return styleRow
  end
  local merged = {}
  for k, v in pairs(styleRow) do
    merged[k] = v
  end
  if type(caseRow.BoardBGImg) == "string" and caseRow.BoardBGImg ~= "" then
    merged.ClueBoardBgImagePath = caseRow.BoardBGImg
  end
  if "string" == type(caseRow.IconPath) and "" ~= caseRow.IconPath then
    merged.ClueBoardCaseTitleIconImagePath = caseRow.IconPath
  end
  if "string" == type(caseRow.CaseIconPath) and "" ~= caseRow.CaseIconPath then
    merged.CaseBoardTitleIconPath = caseRow.CaseIconPath
  end
  if nil == overrideRowByCaseId then
    overrideRowByCaseId = {}
  end
  overrideRowByCaseId[caseID] = merged
  return merged
end

return M
