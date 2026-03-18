-- JavaScript Linter Plugin for FerrisPad v1.0.0
local M = {
    name = "JavaScript Lint",
    version = "1.0.0",
    description = "Run ESLint on JavaScript and TypeScript files"
}

-- Supported file extensions
local JS_EXTENSIONS = {
    js = true, jsx = true, ts = true, tsx = true, mjs = true, cjs = true
}

-- Helper to read boolean config
local function is_lint_on_save(api)
    local val = api:get_config("lint_on_save")
    return val == nil or val == "true" or val == true
end

-- Split a string by spaces (for extra args)
local function split_args(str)
    local args = {}
    for arg in str:gmatch("%S+") do
        table.insert(args, arg)
    end
    return args
end

-- Find eslint: check local node_modules first, then global
local function find_eslint(api)
    local file_dir = api:get_file_dir()
    if file_dir then
        local paths = {
            file_dir .. "/node_modules/.bin/eslint",
            file_dir .. "/../node_modules/.bin/eslint",
            file_dir .. "/../../node_modules/.bin/eslint",
        }
        for _, p in ipairs(paths) do
            if api:file_exists(p) then
                api:log("Found eslint in node_modules: " .. p)
                return p
            end
        end
    end
    if api:command_exists("eslint") then
        return "eslint"
    end
    return nil
end

-- Parse ESLint JSON output
-- ESLint --format=json produces:
-- [{ "filePath": "...", "messages": [
--   { "ruleId": "no-unused-vars", "severity": 2, "message": "...", "line": 5, "column": 7 }
-- ]}]
local function parse_eslint_output(json_str, api)
    local diagnostics = {}

    -- Iterate over each message object in the JSON
    local i = 1
    while i <= #json_str do
        -- Find "ruleId" field (can be null for parse errors)
        local rs, re = json_str:find('"ruleId"%s*:', i)
        if not rs then break end

        -- Extract ruleId value (string or null)
        local rule_id = nil
        local after_colon = json_str:sub(re + 1, re + 200)
        local _, _, rid = after_colon:find('^%s*"([^"]*)"')
        if rid then
            rule_id = rid
        end

        -- Extract severity (look backwards or forwards from ruleId)
        -- ESLint puts severity before ruleId in the object
        local region_start = math.max(1, rs - 100)
        local region = json_str:sub(region_start, re + 300)

        local _, _, sev_str = region:find('"severity"%s*:%s*(%d+)')
        local severity = tonumber(sev_str) or 2

        -- Extract message
        local _, _, message = region:find('"message"%s*:%s*"(.-)"')

        -- Extract line and column
        local _, _, line_str = region:find('"line"%s*:%s*(%d+)')
        local _, _, col_str = region:find('"column"%s*:%s*(%d+)')

        local line = tonumber(line_str)
        local col = tonumber(col_str)

        api:log("eslint: rule=" .. tostring(rule_id) .. " sev=" .. tostring(severity)
            .. " line=" .. tostring(line) .. " msg=" .. tostring(message and message:sub(1, 40)))

        if message and line then
            local level = severity == 2 and "error" or "warning"

            -- Build display message
            local display_msg
            if rule_id then
                display_msg = rule_id .. ": " .. message
            else
                display_msg = message
            end

            -- Build doc URL for core ESLint rules (no slash in ruleId)
            local url = nil
            if rule_id and not rule_id:find("/") then
                url = "https://eslint.org/docs/latest/rules/" .. rule_id
            end

            table.insert(diagnostics, {
                line = line,
                column = col or 1,
                message = display_msg,
                level = level,
                url = url
            })
        end

        i = re + 1
    end

    api:log("eslint parsed " .. #diagnostics .. " diagnostics")
    return diagnostics
end

-- Run eslint and collect diagnostics
local function run_eslint(api, path)
    local eslint_cmd = find_eslint(api)
    if not eslint_cmd then
        return {}, false
    end

    api:log("Running eslint...")

    -- Build arguments: --format=json <path> [extra_args...]
    local args = {"--format=json", path}

    -- Append extra arguments from config
    local extra_args = api:get_config("eslint_args") or ""
    if extra_args ~= "" then
        for _, arg in ipairs(split_args(extra_args)) do
            table.insert(args, arg)
        end
    end

    local result = api:run_command(eslint_cmd, table.unpack(args))
    if result and result.stdout and #result.stdout > 2 then
        return parse_eslint_output(result.stdout, api), true
    end
    return {}, true
end

-- Core lint logic (no lint_on_save gate)
local function run_lint(api, path, content)
    local ext = api:get_file_extension()
    if not JS_EXTENSIONS[ext] or not path then
        return nil
    end

    local diags, available = run_eslint(api, path)

    if not available then
        return { diagnostics = {}, highlights = {},
            status_message = { level = "warning",
                text = "[JS Lint] ESLint not found. Install via: npm install -g eslint" } }
    end

    api:log("Total: " .. #diags .. " diagnostics")

    local highlights = {}
    for _, d in ipairs(diags) do
        local color = d.level == "error" and "error" or "warning"
        table.insert(highlights, {
            line = d.line,
            inline = {{ start_col = d.column or 1, end_col = nil, color = color }}
        })
    end

    return { diagnostics = diags, highlights = highlights }
end

-- On save: gate on lint_on_save config
function M.on_document_lint(api, path, content)
    if not is_lint_on_save(api) then return nil end
    return run_lint(api, path, content)
end

-- Manual trigger bypasses lint_on_save gate
function M.on_highlight_request(api, path, content)
    return run_lint(api, path, content)
end

-- Handle menu actions
function M.on_menu_action(api, action, path, content)
    if action == "lint" then
        return run_lint(api, path, content)
    end
    return {}
end

return M
