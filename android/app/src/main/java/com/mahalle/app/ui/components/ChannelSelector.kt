// ui/components/ChannelSelector.kt - iOS ile TAM EŞLEŞTİRİLMİŞ
package com.mahalle.app.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.KeyboardArrowDown
import androidx.compose.material.icons.filled.LocationOn
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.mahalle.app.data.models.City

@Composable
fun ChannelSelector(
    selectedCity: String,
    selectedNeighborhood: String?,
    onCitySelected: (String) -> Unit,
    onNeighborhoodSelected: (String?) -> Unit,
    modifier: Modifier = Modifier
) {
    var showCityPicker by remember { mutableStateOf(false) }
    var showNeighborhoodPicker by remember { mutableStateOf(false) }
    
    val neighborhoods = remember(selectedCity) {
        City.findNeighborhoods(forCity = selectedCity)
    }
    
    // iOS VStack(spacing: 12) benzeri
    Column(
        modifier = modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        // iOS HStack + padding + background + cornerRadius benzeri
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .background(
                    Color(0xFFF2F2F7), // iOS systemGray6
                    shape = RoundedCornerShape(12.dp)
                )
                .padding(16.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            // iOS Image(systemName: "location.fill") .foregroundColor(.blue)
            Icon(
                imageVector = Icons.Default.LocationOn,
                contentDescription = null,
                tint = Color(0xFF007AFF), // iOS blue
                modifier = Modifier.size(20.dp)
            )
            
            // City button - iOS Button + HStack + Text + Image(systemName: "chevron.down")
            TextButton(
                onClick = { showCityPicker = true },
                contentPadding = PaddingValues(0.dp),
                colors = ButtonDefaults.textButtonColors(
                    contentColor = MaterialTheme.colorScheme.onSurface
                )
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    Text(
                        text = selectedCity,
                        style = MaterialTheme.typography.titleMedium, // iOS .headline
                        fontWeight = FontWeight.Medium
                    )
                    Icon(
                        imageVector = Icons.Default.KeyboardArrowDown,
                        contentDescription = null,
                        modifier = Modifier.size(16.dp),
                        tint = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f)
                    )
                }
            }
            
            // iOS Text("•") .foregroundColor(.secondary)
            Text(
                text = "•",
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f),
                style = MaterialTheme.typography.bodyLarge
            )
            
            // Neighborhood button veya "Tüm Mahalleler"
            if (selectedNeighborhood != null) {
                TextButton(
                    onClick = { showNeighborhoodPicker = true },
                    contentPadding = PaddingValues(0.dp),
                    colors = ButtonDefaults.textButtonColors(
                        contentColor = MaterialTheme.colorScheme.onSurface
                    )
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Text(
                            text = selectedNeighborhood,
                            style = MaterialTheme.typography.bodyMedium // iOS .subheadline
                        )
                        Icon(
                            imageVector = Icons.Default.KeyboardArrowDown,
                            contentDescription = null,
                            modifier = Modifier.size(16.dp),
                            tint = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f)
                        )
                    }
                }
            } else {
                TextButton(
                    onClick = { showNeighborhoodPicker = true },
                    contentPadding = PaddingValues(0.dp),
                    colors = ButtonDefaults.textButtonColors(
                        contentColor = Color(0xFF007AFF) // iOS blue
                    )
                ) {
                    Text(
                        text = "Tüm Mahalleler",
                        style = MaterialTheme.typography.bodyMedium // iOS .subheadline
                    )
                }
            }
            
            Spacer(modifier = Modifier.weight(1f))
        }
    }
    
    // iOS .sheet(isPresented: $showCityPicker) { CityPickerView }
    if (showCityPicker) {
        CityPickerSheet(
            selectedCity = selectedCity,
            cities = City.turkishCities,
            onCitySelected = { city ->
                onCitySelected(city.name)
                onNeighborhoodSelected(null) // Reset neighborhood when city changes
                showCityPicker = false
            },
            onDismiss = { showCityPicker = false }
        )
    }
    
    if (showNeighborhoodPicker) {
        NeighborhoodPickerSheet(
            selectedNeighborhood = selectedNeighborhood,
            neighborhoods = neighborhoods,
            onNeighborhoodSelected = { neighborhood ->
                onNeighborhoodSelected(neighborhood)
                showNeighborhoodPicker = false
            },
            onDismiss = { showNeighborhoodPicker = false }
        )
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CityPickerSheet(
    selectedCity: String,
    cities: List<City>,
    onCitySelected: (City) -> Unit,
    onDismiss: () -> Unit
) {
    // iOS NavigationView + List + Button + HStack + checkmark benzeri
    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp)
        ) {
            Text(
                text = "Şehir Seç",
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(bottom = 16.dp)
            )
            
            cities.forEach { city ->
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable { onCitySelected(city) }
                        .padding(vertical = 12.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = city.name,
                        style = MaterialTheme.typography.bodyLarge,
                        color = MaterialTheme.colorScheme.onSurface
                    )
                    if (selectedCity == city.name) {
                        Icon(
                            imageVector = Icons.Default.Check,
                            contentDescription = null,
                            tint = Color(0xFF007AFF), // iOS blue
                            modifier = Modifier.size(20.dp)
                        )
                    }
                }
                Divider()
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun NeighborhoodPickerSheet(
    selectedNeighborhood: String?,
    neighborhoods: List<String>,
    onNeighborhoodSelected: (String?) -> Unit,
    onDismiss: () -> Unit
) {
    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp)
        ) {
            Text(
                text = "Mahalle Seç",
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(bottom = 16.dp)
            )
            
            // "Tüm Mahalleler" option
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .clickable { onNeighborhoodSelected(null) }
                    .padding(vertical = 12.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "Tüm Mahalleler",
                    style = MaterialTheme.typography.bodyLarge,
                    color = MaterialTheme.colorScheme.onSurface
                )
                if (selectedNeighborhood == null) {
                    Icon(
                        imageVector = Icons.Default.Check,
                        contentDescription = null,
                        tint = Color(0xFF007AFF), // iOS blue
                        modifier = Modifier.size(20.dp)
                    )
                }
            }
            Divider()
            
            neighborhoods.forEach { neighborhood ->
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable { onNeighborhoodSelected(neighborhood) }
                        .padding(vertical = 12.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = neighborhood,
                        style = MaterialTheme.typography.bodyLarge,
                        color = MaterialTheme.colorScheme.onSurface
                    )
                    if (selectedNeighborhood == neighborhood) {
                        Icon(
                            imageVector = Icons.Default.Check,
                            contentDescription = null,
                            tint = Color(0xFF007AFF), // iOS blue
                            modifier = Modifier.size(20.dp)
                        )
                    }
                }
                Divider()
            }
        }
    }
}
