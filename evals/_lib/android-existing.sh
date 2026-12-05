#!/bin/bash
# Usage: android-existing.sh — an existing Android app ("Shule") whose feature modules keep previews in separate *Preview.kt files.
set -euo pipefail
w() { mkdir -p "$(dirname "$1")"; cat > "$1"; }
w settings.gradle.kts <<'K'
rootProject.name = "Shule"
include(":app", ":core:ui", ":feature:attendance")
K
w README.md <<'K'
# Shule
School transport app for drivers. Android only, Jetpack Compose, Hilt, MVVM with one UiState per screen.
K
w core/ui/src/main/kotlin/ke/shule/core/ui/theme/ShuleTheme.kt <<'K'
package ke.shule.core.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable

@Composable
fun ShuleTheme(darkTheme: Boolean = false, content: @Composable () -> Unit) = MaterialTheme(content = content)
K
w core/ui/src/main/kotlin/ke/shule/core/ui/preview/PreviewContent.kt <<'K'
package ke.shule.core.ui.preview

import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import ke.shule.core.ui.theme.ShuleTheme

/** Wrap every component preview in this: theme + Surface. */
@Composable
fun PreviewContent(darkTheme: Boolean = false, content: @Composable () -> Unit) {
    ShuleTheme(darkTheme) { Surface { content() } }
}

/** Wrap every screen preview in this: theme + full-size Surface. */
@Composable
fun ScreenPreviewContent(darkTheme: Boolean = false, content: @Composable () -> Unit) {
    ShuleTheme(darkTheme) { Surface(Modifier.fillMaxSize()) { content() } }
}
K
A=feature/attendance/src/main/kotlin/ke/shule/feature/attendance
w $A/screens/AttendanceScreen.kt <<'K'
package ke.shule.feature.attendance.screens

import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle

@Composable
fun AttendanceScreen(viewModel: AttendanceViewModel = hiltViewModel()) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    AttendanceScreenContent(state = state)
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AttendanceScreenContent(state: AttendanceUiState) {
    Scaffold(topBar = { TopAppBar(title = { Text("Attendance") }) }) { padding ->
        LazyColumn(Modifier.padding(padding)) {
            items(state.trips) { Text(it) }
        }
    }
}
K
w $A/screens/AttendanceUiState.kt <<'K'
package ke.shule.feature.attendance.screens

data class AttendanceUiState(val trips: List<String> = emptyList())
K
w $A/screens/AttendanceViewModel.kt <<'K'
package ke.shule.feature.attendance.screens

import androidx.lifecycle.ViewModel
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import javax.inject.Inject

@HiltViewModel
class AttendanceViewModel @Inject constructor() : ViewModel() {
    private val _uiState = MutableStateFlow(AttendanceUiState())
    val uiState: StateFlow<AttendanceUiState> = _uiState
}
K
w $A/screens/AttendancePreview.kt <<'K'
package ke.shule.feature.attendance.screens

import androidx.compose.runtime.Composable
import androidx.compose.ui.tooling.preview.Preview
import ke.shule.core.ui.preview.ScreenPreviewContent

@Preview(name = "Light")
@Composable
private fun AttendanceScreenLightPreview() {
    ScreenPreviewContent { AttendanceScreenContent(AttendanceUiState(trips = listOf("Morning run", "Afternoon run"))) }
}

@Preview(name = "Dark")
@Composable
private fun AttendanceScreenDarkPreview() {
    ScreenPreviewContent(darkTheme = true) { AttendanceScreenContent(AttendanceUiState(trips = listOf("Morning run"))) }
}
K
