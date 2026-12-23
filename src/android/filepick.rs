//! The `rfd::FileDialog` calls the app makes, on Android: the system's document picker
//! (android/java), whose picks are copied into the app's cache so they're plain files.

use std::path::PathBuf;

#[derive(Default)]
pub struct FileDialog {
    exts: Vec<String>,
    file_name: Option<String>,
}

impl FileDialog {
    pub fn new() -> Self {
        Self::default()
    }

    pub fn set_title(self, _title: impl Into<String>) -> Self {
        self
    }

    pub fn set_directory(self, _dir: impl AsRef<std::path::Path>) -> Self {
        self
    }

    pub fn add_filter(mut self, _name: impl Into<String>, exts: &[impl ToString]) -> Self {
        self.exts.extend(exts.iter().map(ToString::to_string));
        self
    }

    pub fn pick_file(self) -> Option<PathBuf> {
        crate::platform::pick_files(&self.exts, false).and_then(|f| f.into_iter().next())
    }

    pub fn pick_files(self) -> Option<Vec<PathBuf>> {
        crate::platform::pick_files(&self.exts, true)
    }

    /// Android apps can't write to a folder picked this way as a plain path: the download
    /// folder stays where it is.
    pub fn pick_folder(self) -> Option<PathBuf> {
        None
    }

    pub fn set_file_name(mut self, name: impl Into<String>) -> Self {
        self.file_name = Some(name.into());
        self
    }

    /// Exports land in the phone's Download folder under the suggested name; there is
    /// no save dialog to pick another place with.
    pub fn save_file(self) -> Option<PathBuf> {
        let name = self.file_name?;
        let dir = PathBuf::from("/storage/emulated/0/Download");
        if std::fs::create_dir_all(&dir).is_ok() {
            return Some(dir.join(name));
        }
        crate::platform::app().and_then(|a| a.external_data_path()).map(|d| d.join(name))
    }
}
