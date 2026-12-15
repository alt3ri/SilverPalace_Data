local ERROR_TYPE_DEFINITION_PATH = "Global/GlobalSystem/AutomationSystem/Config/ErrorTypeDefinition"
local DEFAULT_ERROR_CATEGORY = {
  UserError = "UserError",
  DependencyError = "DependencyError"
}
local configurationErrors = {}

local function addConfigurationError(reason, fields)
  local item = {Reason = reason}
  for key, value in pairs(fields or {}) do
    item[key] = value
  end
  configurationErrors[#configurationErrors + 1] = item
end

local loadOk, loadedDefinition = pcall(require, ERROR_TYPE_DEFINITION_PATH)
local ErrorTypeDefinition = loadedDefinition
local definitionLoaded = loadOk and type(ErrorTypeDefinition) == "table"
if not definitionLoaded then
  addConfigurationError("ErrorTypeDefinitionLoadFailed", {
    Detail = tostring(loadedDefinition)
  })
  ErrorTypeDefinition = {
    ErrorList = {}
  }
end
local AutomationErrorInfo = {}
AutomationErrorInfo.ErrorCategory = {}
AutomationErrorInfo.ErrorEnum = {}
AutomationErrorInfo.ErrorInfo = {}

function AutomationErrorInfo.ErrorInfo.New(ErrorEnumValue, ErrorCategoryValue, ErrorDescriptionValue)
  return {
    ErrorEnum = ErrorEnumValue,
    ErrorCategory = ErrorCategoryValue,
    ErrorDescription = ErrorDescriptionValue
  }
end

local function isNonEmptyString(value)
  return type(value) == "string" and "" ~= value
end

local configuredCategory = ErrorTypeDefinition.ErrorCategory
if definitionLoaded and "table" ~= type(configuredCategory) then
  addConfigurationError("ErrorCategoryMustBeTable", {
    Detail = type(configuredCategory)
  })
elseif "table" == type(configuredCategory) then
  for categoryName, categoryValue in pairs(configuredCategory) do
    if not isNonEmptyString(categoryName) or not isNonEmptyString(categoryValue) then
      addConfigurationError("InvalidErrorCategoryEntry", {
        CategoryName = tostring(categoryName),
        ErrorCategory = tostring(categoryValue)
      })
    else
      AutomationErrorInfo.ErrorCategory[categoryName] = categoryValue
    end
  end
end
AutomationErrorInfo.ErrorCategory.UserError = DEFAULT_ERROR_CATEGORY.UserError
AutomationErrorInfo.ErrorCategory.DependencyError = DEFAULT_ERROR_CATEGORY.DependencyError
local registeredCategorySet = {}
for _, categoryValue in pairs(AutomationErrorInfo.ErrorCategory) do
  if isNonEmptyString(categoryValue) then
    registeredCategorySet[categoryValue] = true
  end
end
local _ERROR_INFO_MAP = {}
local errorList = ErrorTypeDefinition.ErrorList
if "table" ~= type(errorList) then
  addConfigurationError("ErrorListMustBeTable", {
    Detail = type(errorList)
  })
  errorList = {}
end
for index, definition in ipairs(errorList) do
  if "table" ~= type(definition) then
    addConfigurationError("ErrorDefinitionMustBeTable", {
      EntryIndex = index,
      Detail = type(definition)
    })
  else
    local errorEnum = definition.ErrorEnum
    local errorCategory = definition.ErrorCategory
    local errorDescription = definition.ErrorDescription
    local canRegister = true
    if not isNonEmptyString(errorEnum) then
      addConfigurationError("InvalidErrorEnum", {
        EntryIndex = index,
        ErrorEnum = tostring(errorEnum)
      })
      canRegister = false
    elseif AutomationErrorInfo.ErrorEnum[errorEnum] ~= nil then
      addConfigurationError("DuplicateErrorEnum", {EntryIndex = index, ErrorEnum = errorEnum})
      canRegister = false
    end
    if canRegister then
      if not registeredCategorySet[errorCategory] then
        addConfigurationError("UnregisteredErrorCategory", {
          EntryIndex = index,
          ErrorEnum = errorEnum,
          ErrorCategory = tostring(errorCategory)
        })
        errorCategory = AutomationErrorInfo.ErrorCategory.DependencyError
      end
      if not isNonEmptyString(errorDescription) then
        addConfigurationError("InvalidErrorDescription", {EntryIndex = index, ErrorEnum = errorEnum})
        errorDescription = "\230\156\170\230\183\187\229\138\160\232\175\180\230\152\142"
      end
      AutomationErrorInfo.ErrorEnum[errorEnum] = errorEnum
      _ERROR_INFO_MAP[errorEnum] = {ErrorCategory = errorCategory, ErrorDescription = errorDescription}
    end
  end
end

function AutomationErrorInfo.GetConfigurationErrors()
  local result = {}
  for index, source in ipairs(configurationErrors) do
    local item = {}
    for key, value in pairs(source) do
      item[key] = value
    end
    result[index] = item
  end
  return result
end

function AutomationErrorInfo.GetErrorInfo(ErrorEnumValue)
  local info = _ERROR_INFO_MAP[ErrorEnumValue]
  if nil ~= info then
    return AutomationErrorInfo.ErrorInfo.New(ErrorEnumValue, info.ErrorCategory, info.ErrorDescription)
  end
  return AutomationErrorInfo.ErrorInfo.New(ErrorEnumValue, AutomationErrorInfo.ErrorCategory.DependencyError, "\230\156\170\230\183\187\229\138\160\232\175\180\230\152\142")
end

return AutomationErrorInfo
