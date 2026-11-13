//! Windows registry read helpers for Redo Rescue Pro.

pub const APP_KEY: &str = "Software\\Redo\\Redo Rescue Pro";
pub const UNINSTALL_KEY: &str = "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\Redo Rescue Pro";

pub struct RegValue<'a> {
    pub name: &'a str,
    pub value: String,
}

pub fn app_key_values() -> Vec<RegValue<'static>> {
    vec![
        RegValue { name: "InstallPath", value: format!("%PROGRAMFILES%\\Redo Rescue Pro") },
        RegValue { name: "Version",     value: String::from("v3.6.26") },
        RegValue { name: "Channel",     value: String::from("stable") },
    ]
}

pub fn uninstall_strings() -> Vec<RegValue<'static>> {
    vec![
        RegValue { name: "DisplayName",     value: String::from("Redo Rescue Pro") },
        RegValue { name: "Publisher",       value: String::from("Redo") },
        RegValue { name: "UninstallString", value: format!("\"%PROGRAMFILES%\\Redo Rescue Pro\\uninstall.exe\"") },
    ]
}
