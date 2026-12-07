#!/bin/bash
# Usage: kmp.sh  — writes a small Compose Multiplatform project ("Tembea") into the current directory.
set -euo pipefail
w() { mkdir -p "$(dirname "$1")"; cat > "$1"; }

w settings.gradle.kts <<'K'
rootProject.name = "Tembea"
include(":shared", ":androidApp", ":core:ui", ":core:domain", ":core:data", ":feature:trips", ":feature:profile")
K
w README.md <<'K'
# Tembea
Ride booking app. Kotlin Multiplatform (Android + iOS) with Compose Multiplatform UI, Koin for DI,
Navigation 3 for navigation. Modules live in folders: `core/ui`, `core/domain`, `core/data`, `feature/*`.
Sources are in `src/` directly (Amper-style layout), e.g. `core/ui/src/...`.
Build: `./gradlew build`. Tests: `./gradlew allTests`.
K
w gradle/libs.versions.toml <<'K'
[versions]
kotlin = "2.2.20"
compose-multiplatform = "1.9.0"
koin = "4.1.0"
navigation3 = "1.0.0"
[libraries]
koin-compose-viewmodel = { module = "io.insert-koin:koin-compose-viewmodel", version.ref = "koin" }
[plugins]
kotlin-multiplatform = { id = "org.jetbrains.kotlin.multiplatform", version.ref = "kotlin" }
compose-multiplatform = { id = "org.jetbrains.compose", version.ref = "compose-multiplatform" }
K
for m in core/ui core/domain core/data feature/trips feature/profile shared; do
w $m/build.gradle.kts <<'K'
plugins {
    alias(libs.plugins.kotlin.multiplatform)
    alias(libs.plugins.compose.multiplatform)
}
kotlin { androidTarget(); iosArm64(); iosSimulatorArm64() }
K
done

w core/ui/src/theme/TembeaTheme.kt <<'K'
package ke.tembea.core.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable

@Composable
fun TembeaTheme(darkTheme: Boolean = false, content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = if (darkTheme) darkColorScheme() else lightColorScheme(), content = content)
}
K
w core/ui/src/components/TembeaScaffold.kt <<'K'
package ke.tembea.core.ui.components

import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier

/** The app's screen scaffold: theme background, insets and the shared snackbar host. */
@Composable
fun TembeaScaffold(
    modifier: Modifier = Modifier,
    topBar: @Composable () -> Unit = {},
    bottomBar: @Composable () -> Unit = {},
    snackbarHostState: SnackbarHostState = remember { SnackbarHostState() },
    content: @Composable (PaddingValues) -> Unit,
) {
    Scaffold(
        modifier = modifier,
        topBar = topBar,
        bottomBar = bottomBar,
        snackbarHost = { SnackbarHost(snackbarHostState) },
        content = content,
    )
}
K
w core/ui/src/components/TembeaButton.kt <<'K'
package ke.tembea.core.ui.components

import androidx.compose.material3.Button
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier

@Composable
fun TembeaButton(text: String, onClick: () -> Unit, modifier: Modifier = Modifier) {
    Button(onClick = onClick, modifier = modifier) { Text(text) }
}
K
w core/ui/src/preview/PreviewWrappers.kt <<'K'
package ke.tembea.core.ui.preview

import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ke.tembea.core.ui.theme.TembeaTheme

@Composable
fun ComponentPreviewSurface(darkTheme: Boolean = false, content: @Composable () -> Unit) {
    TembeaTheme(darkTheme) { Surface { androidx.compose.foundation.layout.Box(Modifier.padding(8.dp)) { content() } } }
}

@Composable
fun ScreenPreviewSurface(darkTheme: Boolean = false, content: @Composable () -> Unit) {
    TembeaTheme(darkTheme) { Surface(Modifier.fillMaxSize()) { content() } }
}
K
w core/ui/src/preview/PreviewAnnotations.kt <<'K'
package ke.tembea.core.ui.preview

import org.jetbrains.compose.ui.tooling.preview.Preview

@Preview(name = "Light")
@Preview(name = "Dark")
@Preview(name = "Large font", fontScale = 2f)
annotation class TembeaComponentPreviews

@Preview(name = "Phone", widthDp = 411, heightDp = 891)
@Preview(name = "Tablet", widthDp = 1280, heightDp = 800)
@Preview(name = "Large font", fontScale = 2f)
annotation class TembeaScreenPreviews
K
w core/ui/src/mvi/TembeaViewModel.kt <<'K'
package ke.tembea.core.ui.mvi

import androidx.lifecycle.ViewModel
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.receiveAsFlow
import kotlinx.coroutines.flow.update

abstract class TembeaViewModel<S, E, F>(initialState: S) : ViewModel() {
    private val _state = MutableStateFlow(initialState)
    val state: StateFlow<S> = _state.asStateFlow()
    private val _effects = Channel<F>(Channel.BUFFERED)
    val effects = _effects.receiveAsFlow()

    protected fun setState(reduce: S.() -> S) = _state.update(reduce)
    protected suspend fun sendEffect(effect: F) = _effects.send(effect)
    abstract fun onEvent(event: E)
}
K
w core/domain/src/result/DomainResult.kt <<'K'
package ke.tembea.core.domain.result

sealed interface DomainResult<out T> {
    data class Success<T>(val data: T) : DomainResult<T>
    data class Failure(val error: DomainError) : DomainResult<Nothing>
}

sealed interface DomainError {
    data object Network : DomainError
    data object Storage : DomainError
    data class Unknown(val cause: Throwable) : DomainError
}

inline fun <T> DomainResult<T>.onSuccess(block: (T) -> Unit): DomainResult<T> = also { if (it is DomainResult.Success) block(it.data) }
inline fun <T> DomainResult<T>.onFailure(block: (DomainError) -> Unit): DomainResult<T> = also { if (it is DomainResult.Failure) block(it.error) }
inline fun <T, R> DomainResult<T>.map(transform: (T) -> R): DomainResult<R> = when (this) {
    is DomainResult.Success -> DomainResult.Success(transform(data))
    is DomainResult.Failure -> this
}
fun <T> DomainResult<T>.getOrNull(): T? = (this as? DomainResult.Success)?.data
K
w core/domain/src/auth/AuthRepository.kt <<'K'
package ke.tembea.core.domain.auth

import ke.tembea.core.domain.auth.models.UserDomain
import ke.tembea.core.domain.result.DomainResult

interface AuthRepository {
    suspend fun currentUser(): DomainResult<UserDomain>
}
K
w core/domain/src/auth/models/UserDomain.kt <<'K'
package ke.tembea.core.domain.auth.models

data class UserDomain(val id: String, val name: String)
K
w core/data/src/auth/AuthRepositoryImpl.kt <<'K'
package ke.tembea.core.data.auth

import ke.tembea.core.data.session.SessionStore
import ke.tembea.core.domain.auth.AuthRepository
import ke.tembea.core.domain.auth.models.UserDomain
import ke.tembea.core.domain.result.DomainError
import ke.tembea.core.domain.result.DomainResult

internal class AuthRepositoryImpl(private val sessionStore: SessionStore) : AuthRepository {
    override suspend fun currentUser(): DomainResult<UserDomain> =
        sessionStore.user()?.let { DomainResult.Success(it) } ?: DomainResult.Failure(DomainError.Storage)
}
K
w core/data/src/session/SessionStore.kt <<'K'
package ke.tembea.core.data.session

import ke.tembea.core.domain.auth.models.UserDomain

interface SessionStore {
    suspend fun user(): UserDomain?
    /** Removes the stored session. Throws an IOException if storage can't be written. */
    suspend fun clear()
}
K
w core/data/src/di/DataModule.kt <<'K'
package ke.tembea.core.data.di

import ke.tembea.core.data.auth.AuthRepositoryImpl
import ke.tembea.core.domain.auth.AuthRepository
import org.koin.dsl.module

val dataModule = module {
    single<AuthRepository> { AuthRepositoryImpl(get()) }
}
K
w shared/src/navigation/AppNavigation.kt <<'K'
package ke.tembea.shared.navigation

import androidx.compose.runtime.Composable

// Navigation 3 host. Screens are added here as they are built.
@Composable
fun AppNavigation() {
}
K
w androidApp/src/MainActivity.kt <<'K'
package ke.tembea.android

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import ke.tembea.core.ui.theme.TembeaTheme
import ke.tembea.shared.navigation.AppNavigation

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { TembeaTheme { AppNavigation() } }
    }
}
K
mkdir -p feature/trips/src feature/profile/src
if [ "${KMP_LEGACY_SCREEN:-}" = 1 ]; then
sed -i '' 's/":feature:profile")/":feature:profile", ":feature:wallet")/' settings.gradle.kts
w feature/wallet/build.gradle.kts < core/ui/build.gradle.kts
w feature/wallet/src/WalletContent.kt <<'K'
package ke.tembea.feature.wallet

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Button
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import ke.tembea.core.ui.theme.TembeaTheme

data class WalletUiState(val balance: String = "KES 0", val payments: List<String> = emptyList())

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun WalletContent(state: WalletUiState, onTopUp: () -> Unit) {
    Column(Modifier.fillMaxSize()) {
        Scaffold(Modifier.weight(1f), topBar = { TopAppBar(title = { Text("Wallet") }) }) { padding ->
            LazyColumn(Modifier.padding(padding)) {
                item { Text(state.balance) }
                items(state.payments) { Text(it) }
            }
        }
        Button(onClick = onTopUp, modifier = Modifier.padding(16.dp)) { Text("Top up") }
    }
}

@Preview
@Composable
private fun WalletContentPreview() {
    TembeaTheme { WalletContent(WalletUiState("KES 1,250", listOf("Ride to CBD · KES 450")), onTopUp = {}) }
}
K
fi
