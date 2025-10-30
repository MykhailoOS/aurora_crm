# Aurora CRM - Pines UI Component Mapping

## Overview

This document maps each Aurora CRM screen/feature to specific [Pines UI components](https://devdojo.com/pines/docs/introduction). All components are copy-paste from Pines documentation.

**Pines Tech Stack:**
- Alpine.js 3.x (reactive behavior)
- Tailwind CSS 3.x (styling)
- No build step required (CDN or simple bundling)

## Base Layout Structure

### Top Bar (Navigation)
**Components:**
- [Menubar](https://devdojo.com/pines/docs/menubar) - Main navigation
- [Dropdown](https://devdojo.com/pines/docs/dropdown) - User menu, notifications
- [Input](https://devdojo.com/pines/docs/input) - Global search

```html
<nav class="flex items-center justify-between border-b bg-white px-6 py-3">
    <!-- Logo -->
    <div class="flex items-center space-x-8">
        <div class="text-xl font-bold">Aurora CRM</div>
        
        <!-- Menubar Navigation -->
        <div x-data="{ 
            menu: [
                { name: 'Dashboard', href: '/dashboard' },
                { name: 'Contacts', href: '/contacts' },
                { name: 'Deals', href: '/deals' },
                { name: 'Leads', href: '/leads' },
                { name: 'Activities', href: '/activities' }
            ]
        }">
            <!-- Use Pines Menubar component here -->
        </div>
    </div>
    
    <!-- Right side -->
    <div class="flex items-center space-x-4">
        <!-- Global Search -->
        <input type="search" placeholder="Search..." class="rounded-md border px-3 py-2">
        
        <!-- User Dropdown -->
        <div x-data="{ open: false }">
            <!-- Use Pines Dropdown component -->
        </div>
    </div>
</nav>
```

### Left Sidebar (Module Navigation)
**Components:**
- Custom navigation with icons
- Active state indicators

```html
<aside class="w-64 border-r bg-gray-50 p-4">
    <nav x-data="{ active: 'dashboard' }">
        <a href="/dashboard" 
           :class="active === 'dashboard' ? 'bg-blue-100 text-blue-600' : 'text-gray-700'"
           class="flex items-center space-x-3 rounded-lg px-3 py-2 hover:bg-gray-100">
            <svg><!-- icon --></svg>
            <span>Dashboard</span>
        </a>
        <!-- Repeat for each module -->
    </nav>
</aside>
```

### Right Panel (Slide-over)
**Components:**
- [Slide-over](https://devdojo.com/pines/docs/slide-over) - Quick edit panels

```html
<!-- Use Pines Slide-over component for quick edits -->
<div x-data="{ open: false }">
    <button @click="open = true">Quick Edit</button>
    
    <!-- Slide-over from right -->
    <template x-teleport="body">
        <div x-show="open" class="fixed inset-0 z-50">
            <!-- Pines Slide-over implementation -->
        </div>
    </template>
</div>
```

## Screen-by-Screen Component Mapping

### 1. Dashboard

**Components:**
- [Card](https://devdojo.com/pines/docs/card) - Metric cards
- [Table](https://devdojo.com/pines/docs/table) - Recent activities
- Custom charts (Chart.js or similar)

**Layout:**
```html
<div class="grid grid-cols-1 gap-6 md:grid-cols-2 lg:grid-cols-4">
    <!-- Metric Cards -->
    <div class="rounded-lg border bg-white p-6 shadow-sm">
        <div class="text-sm text-gray-600">Total Deals</div>
        <div class="mt-2 text-3xl font-bold">$1.2M</div>
        <div class="mt-2 text-sm text-green-600">↑ 12% from last month</div>
    </div>
    <!-- Repeat for other metrics -->
</div>

<div class="mt-6 grid grid-cols-1 gap-6 lg:grid-cols-2">
    <!-- Pipeline Chart -->
    <div class="rounded-lg border bg-white p-6">
        <h3 class="text-lg font-semibold">Pipeline by Stage</h3>
        <canvas id="pipeline-chart"></canvas>
    </div>
    
    <!-- Recent Activities Table -->
    <div class="rounded-lg border bg-white p-6">
        <h3 class="text-lg font-semibold">Recent Activities</h3>
        <!-- Use Pines Table component -->
    </div>
</div>
```

### 2. Contacts List

**Components:**
- [Table](https://devdojo.com/pines/docs/table) - Main data table
- [Pagination](https://devdojo.com/pines/docs/pagination) - Page navigation
- [Dropdown](https://devdojo.com/pines/docs/dropdown) - Bulk actions
- [Modal](https://devdojo.com/pines/docs/modal) - Create/Import modals
- [Input](https://devdojo.com/pines/docs/input) - Search and filters

**Layout:**
```html
<div class="space-y-4 p-6">
    <!-- Header with actions -->
    <div class="flex items-center justify-between">
        <h1 class="text-2xl font-bold">Contacts</h1>
        <div class="flex space-x-3">
            <button @click="showImportModal = true" class="rounded-md border px-4 py-2">
                Import
            </button>
            <button @click="showCreateModal = true" class="rounded-md bg-blue-600 px-4 py-2 text-white">
                + New Contact
            </button>
        </div>
    </div>
    
    <!-- Filters & Search -->
    <div class="flex items-center space-x-4">
        <input type="search" placeholder="Search contacts..." class="flex-1 rounded-md border px-3 py-2">
        
        <!-- Use Pines Select for filters -->
        <select class="rounded-md border px-3 py-2">
            <option>All Statuses</option>
            <option>Active</option>
            <option>Inactive</option>
        </select>
        
        <select class="rounded-md border px-3 py-2">
            <option>All Owners</option>
            <!-- Dynamic owner list -->
        </select>
    </div>
    
    <!-- Pines Table Component -->
    <div class="overflow-hidden rounded-lg border bg-white">
        <table class="min-w-full divide-y divide-gray-200">
            <thead class="bg-gray-50">
                <tr>
                    <th><input type="checkbox" x-model="selectAll"></th>
                    <th class="px-6 py-3 text-left text-xs font-medium uppercase text-gray-500">Name</th>
                    <th class="px-6 py-3 text-left text-xs font-medium uppercase text-gray-500">Email</th>
                    <th class="px-6 py-3 text-left text-xs font-medium uppercase text-gray-500">Account</th>
                    <th class="px-6 py-3 text-left text-xs font-medium uppercase text-gray-500">Owner</th>
                    <th class="px-6 py-3 text-left text-xs font-medium uppercase text-gray-500">Status</th>
                    <th class="px-6 py-3"></th>
                </tr>
            </thead>
            <tbody class="divide-y divide-gray-200 bg-white">
                <template x-for="contact in contacts" :key="contact.id">
                    <tr class="hover:bg-gray-50">
                        <td class="px-6 py-4">
                            <input type="checkbox" :value="contact.id" x-model="selected">
                        </td>
                        <td class="px-6 py-4">
                            <a :href="`/contacts/${contact.id}`" class="font-medium text-blue-600 hover:underline">
                                <span x-text="contact.first_name + ' ' + contact.last_name"></span>
                            </a>
                        </td>
                        <td class="px-6 py-4 text-sm text-gray-600" x-text="contact.email"></td>
                        <td class="px-6 py-4 text-sm">
                            <span x-text="contact.account?.name || '-'"></span>
                        </td>
                        <td class="px-6 py-4 text-sm" x-text="contact.owner.name"></td>
                        <td class="px-6 py-4">
                            <span class="rounded-full px-2 py-1 text-xs" 
                                  :class="contact.status === 'active' ? 'bg-green-100 text-green-800' : 'bg-gray-100 text-gray-800'"
                                  x-text="contact.status"></span>
                        </td>
                        <td class="px-6 py-4 text-right">
                            <!-- Pines Dropdown for row actions -->
                            <div x-data="{ open: false }">
                                <button @click="open = !open">⋮</button>
                                <!-- Dropdown menu -->
                            </div>
                        </td>
                    </tr>
                </template>
            </tbody>
        </table>
    </div>
    
    <!-- Pines Pagination -->
    <div class="flex items-center justify-between">
        <div class="text-sm text-gray-600">
            Showing 1 to 25 of 150 contacts
        </div>
        <!-- Use Pines Pagination component -->
    </div>
</div>

<!-- Create Modal (Pines Modal component) -->
<template x-if="showCreateModal">
    <!-- Pines Modal implementation -->
</template>
```

### 3. Contact Detail Page

**Components:**
- [Tabs](https://devdojo.com/pines/docs/tabs) - Overview, Activities, Deals, etc.
- [Card](https://devdojo.com/pines/docs/card) - Information sections
- [Slide-over](https://devdojo.com/pines/docs/slide-over) - Quick edit
- [Timeline](https://devdojo.com/pines/docs/timeline) - Activity history
- [Button](https://devdojo.com/pines/docs/button) - Actions

**Layout:**
```html
<div class="p-6">
    <!-- Header with contact info -->
    <div class="flex items-start justify-between">
        <div class="flex items-center space-x-4">
            <div class="h-16 w-16 rounded-full bg-blue-600 flex items-center justify-center text-white text-2xl">
                JD
            </div>
            <div>
                <h1 class="text-2xl font-bold">John Doe</h1>
                <div class="flex items-center space-x-2 text-gray-600">
                    <span>john.doe@example.com</span>
                    <span>•</span>
                    <span>+1 234 567 8900</span>
                </div>
            </div>
        </div>
        
        <div class="flex space-x-2">
            <button @click="slideoverOpen = true" class="rounded-md border px-4 py-2">Edit</button>
            <button class="rounded-md bg-blue-600 px-4 py-2 text-white">Send Email</button>
            <!-- Pines Dropdown for more actions -->
        </div>
    </div>
    
    <!-- Pines Tabs Component -->
    <div class="mt-6" x-data="{ tab: 'overview' }">
        <div class="border-b">
            <nav class="-mb-px flex space-x-8">
                <button @click="tab = 'overview'" 
                        :class="tab === 'overview' ? 'border-blue-600 text-blue-600' : 'border-transparent text-gray-600'"
                        class="border-b-2 px-1 py-4 text-sm font-medium">
                    Overview
                </button>
                <button @click="tab = 'activities'" 
                        :class="tab === 'activities' ? 'border-blue-600 text-blue-600' : 'border-transparent text-gray-600'"
                        class="border-b-2 px-1 py-4 text-sm font-medium">
                    Activities
                </button>
                <button @click="tab = 'deals'" class="border-b-2 border-transparent px-1 py-4 text-sm font-medium text-gray-600">
                    Deals
                </button>
                <button @click="tab = 'messages'" class="border-b-2 border-transparent px-1 py-4 text-sm font-medium text-gray-600">
                    Messages
                </button>
                <button @click="tab = 'documents'" class="border-b-2 border-transparent px-1 py-4 text-sm font-medium text-gray-600">
                    Documents
                </button>
            </nav>
        </div>
        
        <!-- Tab Content -->
        <div class="mt-6">
            <div x-show="tab === 'overview'" class="grid grid-cols-3 gap-6">
                <!-- Left: Contact Info Card -->
                <div class="col-span-2 space-y-6">
                    <div class="rounded-lg border bg-white p-6">
                        <h3 class="font-semibold">Contact Information</h3>
                        <dl class="mt-4 grid grid-cols-2 gap-4">
                            <div>
                                <dt class="text-sm text-gray-600">Email</dt>
                                <dd class="mt-1 font-medium">john.doe@example.com</dd>
                            </div>
                            <div>
                                <dt class="text-sm text-gray-600">Phone</dt>
                                <dd class="mt-1 font-medium">+1 234 567 8900</dd>
                            </div>
                            <!-- More fields -->
                        </dl>
                    </div>
                    
                    <!-- Activity Timeline (Pines Timeline) -->
                    <div class="rounded-lg border bg-white p-6">
                        <h3 class="font-semibold">Recent Activity</h3>
                        <!-- Use Pines Timeline component -->
                    </div>
                </div>
                
                <!-- Right: Related Records -->
                <div class="space-y-6">
                    <div class="rounded-lg border bg-white p-6">
                        <h3 class="font-semibold">Account</h3>
                        <a href="#" class="mt-2 block font-medium text-blue-600">Acme Corp</a>
                    </div>
                    
                    <div class="rounded-lg border bg-white p-6">
                        <h3 class="font-semibold">Owner</h3>
                        <div class="mt-2 flex items-center space-x-2">
                            <div class="h-8 w-8 rounded-full bg-gray-300"></div>
                            <span>Jane Smith</span>
                        </div>
                    </div>
                </div>
            </div>
            
            <div x-show="tab === 'activities'">
                <!-- Activities list with filters -->
            </div>
            
            <div x-show="tab === 'deals'">
                <!-- Related deals table -->
            </div>
            
            <div x-show="tab === 'messages'">
                <!-- Telegram messages -->
            </div>
            
            <div x-show="tab === 'documents'">
                <!-- Document list -->
            </div>
        </div>
    </div>
</div>

<!-- Edit Slide-over (Pines Slide-over) -->
<template x-if="slideoverOpen">
    <!-- Pines Slide-over with form -->
</template>
```

### 4. Deals / Pipeline View

**Components:**
- Kanban board (custom with drag-drop)
- [Card](https://devdojo.com/pines/docs/card) - Deal cards
- [Modal](https://devdojo.com/pines/docs/modal) - Deal detail modal
- [Dropdown](https://devdojo.com/pines/docs/dropdown) - Stage actions

**Layout:**
```html
<div class="p-6">
    <div class="flex items-center justify-between mb-6">
        <h1 class="text-2xl font-bold">Sales Pipeline</h1>
        <button @click="createDealModal = true" class="rounded-md bg-blue-600 px-4 py-2 text-white">
            + New Deal
        </button>
    </div>
    
    <!-- Pipeline Stages (Horizontal Kanban) -->
    <div class="flex space-x-4 overflow-x-auto pb-4" x-data="kanbanBoard()">
        <template x-for="stage in stages" :key="stage.id">
            <div class="flex-shrink-0 w-80">
                <!-- Stage Header -->
                <div class="rounded-t-lg bg-gray-100 p-4">
                    <div class="flex items-center justify-between">
                        <h3 class="font-semibold" x-text="stage.name"></h3>
                        <span class="rounded-full bg-white px-2 py-1 text-xs font-medium" 
                              x-text="stage.deals.length"></span>
                    </div>
                    <div class="mt-1 text-sm text-gray-600">
                        $<span x-text="calculateStageValue(stage)"></span>
                    </div>
                </div>
                
                <!-- Deals in Stage -->
                <div class="space-y-3 rounded-b-lg bg-gray-50 p-4 min-h-[500px]"
                     @drop="onDrop($event, stage.id)"
                     @dragover.prevent
                     @dragenter.prevent>
                    <template x-for="deal in stage.deals" :key="deal.id">
                        <div class="cursor-move rounded-lg border bg-white p-4 shadow-sm hover:shadow"
                             draggable="true"
                             @dragstart="onDragStart($event, deal)">
                            <div class="font-medium" x-text="deal.title"></div>
                            <div class="mt-2 text-sm text-gray-600" x-text="deal.account?.name"></div>
                            <div class="mt-3 flex items-center justify-between">
                                <span class="font-semibold text-green-600">
                                    $<span x-text="deal.amount"></span>
                                </span>
                                <span class="text-xs text-gray-500" x-text="deal.expected_close_date"></span>
                            </div>
                        </div>
                    </template>
                </div>
            </div>
        </template>
    </div>
</div>
```

### 5. Create/Edit Forms (in Modals or Slide-overs)

**Components:**
- [Modal](https://devdojo.com/pines/docs/modal) - Full-page form
- [Slide-over](https://devdojo.com/pines/docs/slide-over) - Quick edit
- [Input](https://devdojo.com/pines/docs/input) - Form fields
- [Select](https://devdojo.com/pines/docs/select) - Dropdowns
- [Textarea](https://devdojo.com/pines/docs/textarea) - Long text
- [Toggle](https://devdojo.com/pines/docs/toggle) - Boolean fields
- [Button](https://devdojo.com/pines/docs/button) - Submit/Cancel

**Layout:**
```html
<!-- Pines Modal for Create Contact -->
<div x-show="showModal" 
     x-cloak
     class="fixed inset-0 z-50 overflow-y-auto"
     @keydown.escape.window="showModal = false">
    <div class="flex min-h-screen items-center justify-center p-4">
        <!-- Backdrop -->
        <div class="fixed inset-0 bg-black bg-opacity-50" @click="showModal = false"></div>
        
        <!-- Modal -->
        <div class="relative w-full max-w-2xl rounded-lg bg-white p-6 shadow-xl">
            <div class="flex items-center justify-between mb-4">
                <h2 class="text-xl font-bold">New Contact</h2>
                <button @click="showModal = false" class="text-gray-400 hover:text-gray-600">
                    <svg class="h-6 w-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                    </svg>
                </button>
            </div>
            
            <!-- Form -->
            <form @submit.prevent="submitForm" class="space-y-4">
                <!-- Pines Input Components -->
                <div class="grid grid-cols-2 gap-4">
                    <div>
                        <label class="block text-sm font-medium text-gray-700">First Name *</label>
                        <input type="text" x-model="form.first_name" required
                               class="mt-1 w-full rounded-md border px-3 py-2 focus:border-blue-500 focus:ring-blue-500">
                        <template x-if="errors.first_name">
                            <p class="mt-1 text-sm text-red-600" x-text="errors.first_name"></p>
                        </template>
                    </div>
                    
                    <div>
                        <label class="block text-sm font-medium text-gray-700">Last Name *</label>
                        <input type="text" x-model="form.last_name" required
                               class="mt-1 w-full rounded-md border px-3 py-2">
                    </div>
                </div>
                
                <div>
                    <label class="block text-sm font-medium text-gray-700">Email</label>
                    <input type="email" x-model="form.email"
                           class="mt-1 w-full rounded-md border px-3 py-2">
                </div>
                
                <div>
                    <label class="block text-sm font-medium text-gray-700">Account</label>
                    <!-- Pines Select with search -->
                    <select x-model="form.account_id" class="mt-1 w-full rounded-md border px-3 py-2">
                        <option value="">Select account...</option>
                        <template x-for="account in accounts" :key="account.id">
                            <option :value="account.id" x-text="account.name"></option>
                        </template>
                    </select>
                </div>
                
                <div>
                    <label class="block text-sm font-medium text-gray-700">Owner *</label>
                    <select x-model="form.owner_id" required class="mt-1 w-full rounded-md border px-3 py-2">
                        <template x-for="user in users" :key="user.id">
                            <option :value="user.id" x-text="user.name"></option>
                        </template>
                    </select>
                </div>
                
                <div>
                    <label class="flex items-center space-x-2">
                        <input type="checkbox" x-model="form.do_not_contact" class="rounded">
                        <span class="text-sm text-gray-700">Do Not Contact</span>
                    </label>
                </div>
                
                <!-- Actions -->
                <div class="flex justify-end space-x-3 pt-4">
                    <button type="button" @click="showModal = false"
                            class="rounded-md border px-4 py-2 hover:bg-gray-50">
                        Cancel
                    </button>
                    <button type="submit"
                            class="rounded-md bg-blue-600 px-4 py-2 text-white hover:bg-blue-700"
                            :disabled="loading">
                        <span x-show="!loading">Create Contact</span>
                        <span x-show="loading">Creating...</span>
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>
```

### 6. Telegram Chat Interface

**Components:**
- Custom message list
- [Input](https://devdojo.com/pines/docs/input) - Message input
- [Button](https://devdojo.com/pines/docs/button) - Send button
- [Slide-over](https://devdojo.com/pines/docs/slide-over) - Link to contact/account

**Layout:**
```html
<div class="flex h-screen">
    <!-- Chat List Sidebar -->
    <div class="w-80 border-r bg-white">
        <div class="border-b p-4">
            <input type="search" placeholder="Search chats..." class="w-full rounded-md border px-3 py-2">
        </div>
        
        <div class="overflow-y-auto">
            <template x-for="chat in chats" :key="chat.id">
                <div @click="selectChat(chat)" 
                     :class="selectedChat?.id === chat.id ? 'bg-blue-50' : 'hover:bg-gray-50'"
                     class="cursor-pointer border-b p-4">
                    <div class="flex items-start justify-between">
                        <div class="flex-1">
                            <div class="font-medium" x-text="chat.title || chat.username"></div>
                            <div class="mt-1 text-sm text-gray-600 truncate" x-text="chat.last_message"></div>
                        </div>
                        <div class="text-xs text-gray-500" x-text="formatTime(chat.last_message_at)"></div>
                    </div>
                    
                    <!-- Linked indicator -->
                    <template x-if="chat.linked_contact">
                        <div class="mt-2 flex items-center text-xs text-blue-600">
                            <svg class="h-3 w-3 mr-1" fill="currentColor" viewBox="0 0 20 20">
                                <path d="M13.586 3.586a2 2 0 112.828 2.828l-.793.793-2.828-2.828.793-.793zM11.379 5.793L3 14.172V17h2.828l8.38-8.379-2.83-2.828z" />
                            </svg>
                            <span x-text="chat.linked_contact.name"></span>
                        </div>
                    </template>
                </div>
            </template>
        </div>
    </div>
    
    <!-- Chat Content -->
    <div class="flex flex-1 flex-col">
        <template x-if="selectedChat">
            <!-- Chat Header -->
            <div class="flex items-center justify-between border-b bg-white p-4">
                <div>
                    <h2 class="font-semibold" x-text="selectedChat.title"></h2>
                    <div class="text-sm text-gray-600">
                        <template x-if="selectedChat.linked_contact">
                            Linked to <a :href="`/contacts/${selectedChat.linked_contact.id}`" 
                                        class="text-blue-600" x-text="selectedChat.linked_contact.name"></a>
                        </template>
                        <template x-if="!selectedChat.linked_contact">
                            <span class="text-orange-600">Not linked</span>
                        </template>
                    </div>
                </div>
                
                <div class="flex space-x-2">
                    <button @click="linkChatModal = true" class="rounded-md border px-3 py-2 text-sm">
                        Link to Contact
                    </button>
                    <button class="rounded-md border px-3 py-2 text-sm">
                        Create Lead
                    </button>
                </div>
            </div>
            
            <!-- Messages -->
            <div class="flex-1 overflow-y-auto bg-gray-50 p-4" x-ref="messageContainer">
                <template x-for="message in messages" :key="message.id">
                    <div :class="message.direction === 'outbound' ? 'flex justify-end' : 'flex justify-start'"
                         class="mb-4">
                        <div :class="message.direction === 'outbound' ? 'bg-blue-600 text-white' : 'bg-white'"
                             class="max-w-md rounded-lg px-4 py-2 shadow">
                            <p x-text="message.text"></p>
                            <div :class="message.direction === 'outbound' ? 'text-blue-100' : 'text-gray-500'"
                                 class="mt-1 text-xs" x-text="formatTime(message.message_date)"></div>
                        </div>
                    </div>
                </template>
            </div>
            
            <!-- Message Input -->
            <div class="border-t bg-white p-4">
                <form @submit.prevent="sendMessage" class="flex space-x-2">
                    <input type="text" x-model="messageText" placeholder="Type a message..."
                           class="flex-1 rounded-md border px-3 py-2">
                    <button type="submit" class="rounded-md bg-blue-600 px-6 py-2 text-white">
                        Send
                    </button>
                </form>
            </div>
        </template>
        
        <template x-if="!selectedChat">
            <div class="flex flex-1 items-center justify-center text-gray-500">
                Select a chat to start messaging
            </div>
        </template>
    </div>
</div>
```

### 7. Reports & Analytics

**Components:**
- Custom chart containers
- [Card](https://devdojo.com/pines/docs/card) - Metric cards
- [Select](https://devdojo.com/pines/docs/select) - Date range filters
- [Table](https://devdojo.com/pines/docs/table) - Data tables

**Layout:**
```html
<div class="p-6">
    <div class="flex items-center justify-between mb-6">
        <h1 class="text-2xl font-bold">Sales Analytics</h1>
        
        <!-- Filters -->
        <div class="flex space-x-3">
            <select class="rounded-md border px-3 py-2">
                <option>This Month</option>
                <option>Last Month</option>
                <option>This Quarter</option>
                <option>Custom Range</option>
            </select>
            
            <button class="rounded-md border px-4 py-2">Export</button>
        </div>
    </div>
    
    <!-- KPI Cards -->
    <div class="grid grid-cols-1 gap-6 md:grid-cols-2 lg:grid-cols-4 mb-6">
        <!-- Use metric card pattern from Dashboard -->
    </div>
    
    <!-- Charts -->
    <div class="grid grid-cols-1 gap-6 lg:grid-cols-2">
        <div class="rounded-lg border bg-white p-6">
            <h3 class="text-lg font-semibold mb-4">Revenue Trend</h3>
            <canvas id="revenue-chart"></canvas>
        </div>
        
        <div class="rounded-lg border bg-white p-6">
            <h3 class="text-lg font-semibold mb-4">Conversion Funnel</h3>
            <canvas id="funnel-chart"></canvas>
        </div>
    </div>
    
    <!-- Detailed Table -->
    <div class="mt-6 rounded-lg border bg-white p-6">
        <h3 class="text-lg font-semibold mb-4">Top Performers</h3>
        <!-- Pines Table -->
    </div>
</div>
```

### 8. Settings Page

**Components:**
- [Tabs](https://devdojo.com/pines/docs/tabs) - Settings sections
- [Toggle](https://devdojo.com/pines/docs/toggle) - Boolean settings
- [Input](https://devdojo.com/pines/docs/input) - Text settings
- [Button](https://devdojo.com/pines/docs/button) - Save actions
- [Toast](https://devdojo.com/pines/docs/toast) - Success messages

**Layout:**
```html
<div class="p-6" x-data="{ tab: 'general' }">
    <h1 class="text-2xl font-bold mb-6">Settings</h1>
    
    <!-- Tabs -->
    <div class="border-b mb-6">
        <nav class="-mb-px flex space-x-8">
            <button @click="tab = 'general'" 
                    :class="tab === 'general' ? 'border-blue-600 text-blue-600' : 'text-gray-600'"
                    class="border-b-2 px-1 py-4 text-sm font-medium">
                General
            </button>
            <button @click="tab = 'integrations'" 
                    :class="tab === 'integrations' ? 'border-blue-600 text-blue-600' : 'text-gray-600'"
                    class="border-b-2 px-1 py-4 text-sm font-medium">
                Integrations
            </button>
            <button @click="tab = 'security'" class="text-gray-600 border-b-2 border-transparent px-1 py-4 text-sm font-medium">
                Security
            </button>
            <button @click="tab = 'customization'" class="text-gray-600 border-b-2 border-transparent px-1 py-4 text-sm font-medium">
                Customization
            </button>
        </nav>
    </div>
    
    <!-- General Settings -->
    <div x-show="tab === 'general'" class="max-w-2xl space-y-6">
        <div class="rounded-lg border bg-white p-6">
            <h3 class="font-semibold mb-4">Company Information</h3>
            
            <div class="space-y-4">
                <div>
                    <label class="block text-sm font-medium text-gray-700">Company Name</label>
                    <input type="text" x-model="settings.company_name" class="mt-1 w-full rounded-md border px-3 py-2">
                </div>
                
                <div>
                    <label class="block text-sm font-medium text-gray-700">Timezone</label>
                    <select x-model="settings.timezone" class="mt-1 w-full rounded-md border px-3 py-2">
                        <option>UTC</option>
                        <option>America/New_York</option>
                        <option>Europe/London</option>
                    </select>
                </div>
                
                <div>
                    <label class="block text-sm font-medium text-gray-700">Default Currency</label>
                    <select x-model="settings.currency" class="mt-1 w-full rounded-md border px-3 py-2">
                        <option>USD</option>
                        <option>EUR</option>
                        <option>GBP</option>
                    </select>
                </div>
            </div>
        </div>
        
        <div class="flex justify-end">
            <button @click="saveSettings" class="rounded-md bg-blue-600 px-4 py-2 text-white">
                Save Changes
            </button>
        </div>
    </div>
    
    <!-- Integrations -->
    <div x-show="tab === 'integrations'" class="max-w-2xl space-y-6">
        <div class="rounded-lg border bg-white p-6">
            <div class="flex items-center justify-between mb-4">
                <div>
                    <h3 class="font-semibold">Telegram Integration</h3>
                    <p class="text-sm text-gray-600">Connect your Telegram bot for messaging</p>
                </div>
                <!-- Pines Toggle -->
                <label class="relative inline-flex items-center cursor-pointer">
                    <input type="checkbox" x-model="settings.telegram_enabled" class="sr-only peer">
                    <div class="w-11 h-6 bg-gray-200 peer-focus:ring-4 peer-focus:ring-blue-300 rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-blue-600"></div>
                </label>
            </div>
            
            <template x-if="settings.telegram_enabled">
                <div class="space-y-4">
                    <div>
                        <label class="block text-sm font-medium text-gray-700">Bot Token</label>
                        <input type="password" x-model="settings.telegram_bot_token" 
                               class="mt-1 w-full rounded-md border px-3 py-2">
                    </div>
                    
                    <div>
                        <label class="block text-sm font-medium text-gray-700">Webhook URL</label>
                        <input type="text" readonly :value="webhookUrl" 
                               class="mt-1 w-full rounded-md border bg-gray-50 px-3 py-2">
                        <p class="mt-1 text-sm text-gray-500">Configure this URL in your Telegram bot settings</p>
                    </div>
                    
                    <button @click="testTelegramConnection" class="rounded-md border px-4 py-2">
                        Test Connection
                    </button>
                </div>
            </template>
        </div>
    </div>
</div>
```

### 9. Notifications & Toasts

**Components:**
- [Toast](https://devdojo.com/pines/docs/toast) - Temporary notifications
- [Notification](https://devdojo.com/pines/docs/notification) - Persistent alerts

**Implementation:**
```html
<!-- Global Toast Container -->
<div x-data="toasts()" @toast.window="add($event.detail)" 
     class="fixed top-4 right-4 z-50 space-y-2">
    <template x-for="toast in list" :key="toast.id">
        <div x-show="toast.visible"
             x-transition:enter="transition ease-out duration-300"
             x-transition:enter-start="opacity-0 translate-x-full"
             x-transition:enter-end="opacity-100 translate-x-0"
             x-transition:leave="transition ease-in duration-200"
             x-transition:leave-start="opacity-100 translate-x-0"
             x-transition:leave-end="opacity-0 translate-x-full"
             :class="{
                 'bg-green-50 border-green-500 text-green-800': toast.type === 'success',
                 'bg-red-50 border-red-500 text-red-800': toast.type === 'error',
                 'bg-blue-50 border-blue-500 text-blue-800': toast.type === 'info'
             }"
             class="flex items-center space-x-3 rounded-lg border-l-4 p-4 shadow-lg">
            <span x-text="toast.message"></span>
            <button @click="remove(toast.id)" class="ml-auto">
                <svg class="h-5 w-5" fill="currentColor" viewBox="0 0 20 20">
                    <path d="M4.293 4.293a1 1 0 011.414 0L10 8.586l4.293-4.293a1 1 0 111.414 1.414L11.414 10l4.293 4.293a1 1 0 01-1.414 1.414L10 11.414l-4.293 4.293a1 1 0 01-1.414-1.414L8.586 10 4.293 5.707a1 1 0 010-1.414z" />
                </svg>
            </button>
        </div>
    </template>
</div>

<script>
function toasts() {
    return {
        list: [],
        add(toast) {
            const id = Date.now();
            this.list.push({ id, ...toast, visible: true });
            setTimeout(() => this.remove(id), 5000);
        },
        remove(id) {
            const index = this.list.findIndex(t => t.id === id);
            if (index !== -1) {
                this.list[index].visible = false;
                setTimeout(() => this.list.splice(index, 1), 300);
            }
        }
    };
}

// Usage: Dispatch toast event
window.dispatchEvent(new CustomEvent('toast', {
    detail: { type: 'success', message: 'Contact created successfully!' }
}));
</script>
```

### 10. Loading States & Empty States

**Components:**
- Custom skeleton loaders
- Empty state illustrations

**Patterns:**
```html
<!-- Loading Skeleton for Table -->
<template x-if="loading">
    <div class="space-y-3">
        <div class="h-12 bg-gray-200 rounded animate-pulse"></div>
        <div class="h-12 bg-gray-200 rounded animate-pulse"></div>
        <div class="h-12 bg-gray-200 rounded animate-pulse"></div>
    </div>
</template>

<!-- Empty State -->
<template x-if="!loading && contacts.length === 0">
    <div class="text-center py-12">
        <svg class="mx-auto h-24 w-24 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <!-- Empty state icon -->
        </svg>
        <h3 class="mt-4 text-lg font-medium text-gray-900">No contacts yet</h3>
        <p class="mt-2 text-sm text-gray-500">Get started by creating your first contact.</p>
        <button @click="showCreateModal = true" class="mt-4 rounded-md bg-blue-600 px-4 py-2 text-white">
            + Create Contact
        </button>
    </div>
</template>
```

## Responsive Patterns

### Mobile Navigation
```html
<!-- Mobile menu button -->
<div class="md:hidden">
    <button @click="mobileMenuOpen = true" class="p-2">
        <svg class="h-6 w-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16" />
        </svg>
    </button>
</div>

<!-- Mobile Slide-over Menu (Pines Slide-over) -->
<template x-if="mobileMenuOpen">
    <!-- Full navigation in slide-over -->
</template>
```

### Responsive Tables
```html
<!-- Desktop: full table -->
<div class="hidden md:block">
    <table class="min-w-full">
        <!-- Full table -->
    </table>
</div>

<!-- Mobile: card list -->
<div class="md:hidden space-y-3">
    <template x-for="contact in contacts" :key="contact.id">
        <div class="rounded-lg border bg-white p-4">
            <div class="font-medium" x-text="contact.name"></div>
            <div class="text-sm text-gray-600" x-text="contact.email"></div>
            <!-- More fields -->
        </div>
    </template>
</div>
```

## Alpine.js Data Management

### Global State with Alpine Store
```html
<script>
document.addEventListener('alpine:init', () => {
    Alpine.store('auth', {
        user: null,
        token: localStorage.getItem('access_token'),
        
        async login(email, password) {
            const response = await fetch('/api/auth/login', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ email, password })
            });
            
            if (response.ok) {
                const data = await response.json();
                this.token = data.access_token;
                this.user = data.user;
                localStorage.setItem('access_token', data.access_token);
                return true;
            }
            return false;
        },
        
        logout() {
            this.token = null;
            this.user = null;
            localStorage.removeItem('access_token');
        }
    });
    
    Alpine.store('api', {
        async request(endpoint, options = {}) {
            const token = Alpine.store('auth').token;
            const response = await fetch(`/api/v1${endpoint}`, {
                ...options,
                headers: {
                    'Content-Type': 'application/json',
                    'Authorization': token ? `Bearer ${token}` : '',
                    ...options.headers
                }
            });
            
            if (!response.ok) {
                if (response.status === 401) {
                    Alpine.store('auth').logout();
                    window.location.href = '/login';
                }
                throw new Error('API request failed');
            }
            
            return response.json();
        }
    });
});
</script>
```

## Summary of Pines Components Used

| CRM Feature | Pines Components |
|------------|------------------|
| Navigation | [Menubar](https://devdojo.com/pines/docs/menubar), [Dropdown](https://devdojo.com/pines/docs/dropdown) |
| Data Lists | [Table](https://devdojo.com/pines/docs/table), [Pagination](https://devdojo.com/pines/docs/pagination) |
| Forms | [Input](https://devdojo.com/pines/docs/input), [Select](https://devdojo.com/pines/docs/select), [Textarea](https://devdojo.com/pines/docs/textarea), [Toggle](https://devdojo.com/pines/docs/toggle) |
| Dialogs | [Modal](https://devdojo.com/pines/docs/modal), [Slide-over](https://devdojo.com/pines/docs/slide-over) |
| Content | [Card](https://devdojo.com/pines/docs/card), [Tabs](https://devdojo.com/pines/docs/tabs), [Timeline](https://devdojo.com/pines/docs/timeline) |
| Feedback | [Toast](https://devdojo.com/pines/docs/toast), [Notification](https://devdojo.com/pines/docs/notification) |
| Actions | [Button](https://devdojo.com/pines/docs/button), [Dropdown](https://devdojo.com/pines/docs/dropdown) |

All components are documented at [Pines UI Documentation](https://devdojo.com/pines/docs/introduction) with copy-paste ready code.
