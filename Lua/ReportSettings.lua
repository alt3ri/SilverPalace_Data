local json = require("Util/Json/dkjson")
local Payload = require("Module/MainModule_DungeonTest/HighScore/RunReportPayload")
local Settings = {}
local SETTINGS_PATH = "Tool/HighScore/ReportSettings.json"

local function check(condition, message)
  assert(condition, SETTINGS_PATH .. ": " .. message)
end

local function isWhitespace(code)
  return 32 == code or code >= 9 and code <= 13 or 133 == code or 160 == code or 5760 == code or code >= 8192 and code <= 8202 or 8232 == code or 8233 == code or 8239 == code or 8287 == code or 12288 == code
end

local function cleanText(value, limit, label)
  check(type(value) == "string" and "" ~= value and utf8.len(value) ~= nil, "invalid " .. label)
  local length, first, last = 0
  for _, code in utf8.codes(value) do
    first = first or code
    last = code
    length = length + (code > 65535 and 2 or 1)
  end
  check(limit >= length and not isWhitespace(first) and not isWhitespace(last), label .. " exceeds its length limit or has surrounding whitespace")
  return value
end

function Settings.Load()
  local root_type = _SP.PathUtil.DirectoryType.Root
  local full_path = _SP.PathUtil.CombinePathByType(SETTINGS_PATH, root_type)
  check(UE.UBlueprintPathsLibrary.FileExists(full_path), "defaults file is missing: " .. full_path)
  local content = _SP.LoadManager:LoadFileToString(SETTINGS_PATH, "DungeonTestHighScore", root_type)
  check(type(content) == "string" and "" ~= content, "defaults file is empty or unreadable: " .. full_path)
  check(#content <= 131072, "defaults file exceeds 128 KiB")
  content = content:gsub("^\239\187\191", "")
  local value, position, error_message = json.decode(content, 1, json.null)
  check(nil == error_message and type(value) == "table", "invalid JSON: " .. tostring(error_message or "expected an object"))
  check(nil ~= content:sub(position):match("^%s*$"), "unexpected data after JSON")
  check(1 == value.schema_version, "unsupported schema_version; expected 1")
  check(type(value.auto_generate) == "boolean", "auto_generate must be a boolean")
  cleanText(value.base_url, 2048, "base_url")
  local url_ok, base_url = pcall(Payload.NormalizeBaseUrl, value.base_url)
  check(url_ok, "invalid base_url: " .. tostring(base_url))
  cleanText(value.template_version_id, 64, "template_version_id")
  local template_ok, template_id = pcall(Payload.OptionalTemplateVersionId, value.template_version_id)
  check(template_ok, "invalid template_version_id: " .. tostring(template_id))
  check("table" == type(value.files) and #value.files >= 1 and #value.files <= 200, "files must contain 1..200 project-relative paths")
  local count = 0
  for key in pairs(value.files) do
    check(type(key) == "number" and key >= 1 and key <= #value.files and key == math.floor(key), "files must be a dense array")
    count = count + 1
  end
  check(count == #value.files, "files must be a dense array")
  local files, seen = {}, {}
  for index, path in ipairs(value.files) do
    cleanText(path, 1024, "files entry " .. tostring(index))
    check(not path:find("[%z\001-\031\127\\:*?\"#@%%]") and path:sub(1, 1) ~= "/" and path:sub(-1) ~= "/" and not path:find("//", 1, true) and not path:find("...", 1, true), "unsafe project-relative path: " .. path)
    for segment in path:gmatch("[^/]+") do
      check("." ~= segment and ".." ~= segment and not segment:match("[ .]$"), "unsafe project-relative path: " .. path)
    end
    check(not seen[path:lower()], "duplicate project-relative path: " .. path)
    seen[path:lower()] = true
    files[index] = path
  end
  return {
    schema_version = 1,
    auto_generate = value.auto_generate,
    base_url = base_url,
    template_version_id = template_id,
    files = files
  }
end

return Settings
